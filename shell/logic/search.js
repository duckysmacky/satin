.pragma library

const SHORTCUTS = {
    yt: ["YouTube", "https://www.youtube.com/results?search_query="],
    gh: ["GitHub", "https://github.com/search?q="],
    wiki: ["Wikipedia", "https://en.wikipedia.org/w/index.php?search="],
    maps: ["Google Maps", "https://www.google.com/maps/search/"],
    so: ["Stack Overflow", "https://stackoverflow.com/search?q="],
    aur: ["AUR", "https://aur.archlinux.org/packages?K="],
    arch: ["Arch Wiki", "https://wiki.archlinux.org/index.php?search="],
    crates: ["crates.io", "https://crates.io/search?q="],
};
const ENGINES = {
    google: ["Google", "https://www.google.com/search?q="],
    duckduckgo: ["DuckDuckGo", "https://duckduckgo.com/?q="],
    brave: ["Brave", "https://search.brave.com/search?q="],
};
const TLDS = ["com", "org", "net", "io", "dev", "eu", "de", "at", "uk", "app", "ai", "gg", "tv", "me", "co", "gov", "edu", "xyz", "rs", "ru"];

function fold(s) { return s.toLowerCase().normalize("NFD").replace(/[\u0300-\u036f]/g, "").replace(/ł/g, "l").replace(/ß/g, "s").replace(/ø/g, "o"); }

// Higher is better, -1 when it does not match. Every word of the query must be somewhere.
function score(query, name) {
    const words = query.split(/\s+/).filter(w => w).map(fold);
    if (!words.length) return -1;
    const low = fold(name);
    // Folding may change the length; then case says nothing about where words start.
    const cased = low.length === name.length ? name : low;
    // QML's engine has no \p{L}.
    const alnum = c => c.toLowerCase() !== c.toUpperCase() || /\d/.test(c);
    const start = i => i === 0 || !alnum(low[i - 1]) || /[A-Z]/.test(cased[i]) && /[a-z]/.test(cased[i - 1]) || /\d/.test(low[i]) && !/\d/.test(low[i - 1]);

    let total = 0;
    for (const w of words) {
        const s = wordScore(w, low, start, alnum);
        if (s < 0) return -1;
        total += s;
    }
    return Math.max(0, total - Math.floor(low.length / 4));
}

function wordScore(q, low, start, alnum) {
    let best = -1;
    for (let i = low.indexOf(q); i >= 0; i = low.indexOf(q, i + 1)) {
        const s = i === 0 && q.length === low.length ? 1000 : i === 0 ? 800 : start(i) ? 600 : 300 - Math.min(i, 40);
        best = Math.max(best, s + q.length * 4);
    }
    if (best >= 0) return best;

    // Initials: "vsc" finds Visual Studio Code.
    const starts = [];
    for (let i = 0; i < low.length; i++) if (alnum(low[i]) && start(i)) starts.push(i);
    if (q.length >= 2 && starts.map(i => low[i]).join("").startsWith(q)) return 500 + q.length * 4;

    // Letters in order, from the start of a word, without big holes.
    if (q.length < 3) return -1;
    for (const s of starts) {
        if (low[s] !== q[0]) continue;
        let at = s, gaps = 0;
        for (let k = 1; k < q.length && at >= 0; k++) {
            const next = low.indexOf(q[k], at + 1);
            gaps += next < 0 ? 0 : next - at - 1;
            at = next;
        }
        if (at >= 0 && gaps <= q.length) best = Math.max(best, 200 - gaps * 15);
    }
    return best;
}

// `yt lofi` -> { name, url }, or null.
function shortcut(query) {
    const m = /^(\S+)\s+(\S.*)$/.exec(query.trim());
    const s = m && Object.prototype.hasOwnProperty.call(SHORTCUTS, m[1].toLowerCase()) ? SHORTCUTS[m[1].toLowerCase()] : null;
    return s ? { name: s[0], url: s[1] + encodeURIComponent(m[2]) } : null;
}

function web(engine, query) {
    const e = ENGINES[engine] || ENGINES.google;
    return { name: e[0], url: e[1] + encodeURIComponent(query) };
}

// `example.com/x` is an address, `file.txt` is not. "" when it is none.
function address(q) {
    q = q.trim();
    if (/\s/.test(q)) return "";
    if (/^https?:\/\/.{3,}/.test(q)) return q;
    const host = q.split("/")[0], tld = host.split(".").pop();
    return /^[^.].*\./.test(host) && TLDS.includes(tld) ? "https://" + q : "";
}
