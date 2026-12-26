.pragma library

const DAYS = [["sunday", "sun"], ["monday", "mon"], ["tuesday", "tue"], ["wednesday", "wed"], ["thursday", "thu"], ["friday", "fri"], ["saturday", "sat"]];
const JOINERS = ["at", "on", "@"];

function addDays(day, n) { return new Date(day.getFullYear(), day.getMonth(), day.getDate() + n); }
function key(day) { return Qt.formatDate(day, "yyyy-MM-dd"); }

function time(token) {
    const m = /^(\d{1,2})(?:[:.](\d{2}))?(am|pm)?$/.exec(token);
    if (!m || (!m[2] && !m[3])) return null;
    let h = parseInt(m[1]);
    if (m[3]) {
        if (h < 1 || h > 12) return null;
        h = h % 12 + (m[3] === "pm" ? 12 : 0);
    }
    const min = parseInt(m[2] || "0");
    return h < 24 && min < 60 ? h * 60 + min : null;
}

// "Dentist at 3 pm tomorrow" -> { title, day: "2026-12-27", minutes: 900 }. Without a time, minutes is -1.
function entry(text, today) {
    const tokens = String(text).trim().split(/\s+/).filter(t => t);
    const words = [];
    let day = null, minutes = -1;
    const dropJoiner = () => { if (words.length && JOINERS.includes(words[words.length - 1].toLowerCase())) words.pop(); };

    for (let i = 0; i < tokens.length; i++) {
        const low = tokens[i].replace(/^[,;]+|[,;]+$/g, "").toLowerCase();
        if (minutes < 0) {
            const next = (tokens[i + 1] || "").toLowerCase();
            const split = next === "am" || next === "pm" ? time(low + next) : null;
            const at = split !== null ? split : time(low);
            if (at !== null) {
                minutes = at;
                if (split !== null) i++;
                dropJoiner();
                continue;
            }
        }
        if (!day) {
            const wd = DAYS.findIndex(d => d.includes(low));
            if (low === "today") day = today;
            else if (low === "tomorrow") day = addDays(today, 1);
            else if (wd >= 0) day = addDays(today, (wd - today.getDay() + 7) % 7 || 7);
            if (day) { dropJoiner(); continue; }
        }
        words.push(tokens[i]);
    }
    const title = words.join(" ").replace(/^[, ]+|[, ]+$/g, "");
    return title ? { title: title, day: key(day || today), minutes: minutes } : null;
}

// `25`, `10m`, `1h 30m`, `90s`, `1:30` -> seconds, 0 when it is none of these.
function duration(text) {
    const t = String(text).trim().toLowerCase(), most = 86400;
    if (/^\d+$/.test(t)) return +t >= 1 && +t <= 1440 ? +t * 60 : 0;

    const clock = /^(\d+):(\d+)$/.exec(t);
    if (clock) {
        const v = +clock[1] * 60 + +clock[2];
        return v <= most ? v : 0;
    }

    const unit = { h: 3600, hr: 3600, hour: 3600, hours: 3600, m: 60, min: 60, mins: 60, minutes: 60, s: 1, sec: 1, secs: 1 };
    const part = /^\s*(\d+(?:[.,]\d+)?)\s*([a-z]+)/;
    let rest = t, total = 0;
    while (rest.trim()) {
        const m = part.exec(rest);
        if (!m || !unit[m[2]]) return 0;
        total += Math.round(parseFloat(m[1].replace(",", ".")) * unit[m[2]]);
        rest = rest.slice(m[0].length);
    }
    return total <= most ? total : 0;
}

function countdown(seconds) {
    const s = Math.max(0, Math.floor(seconds)), pad = n => String(n).padStart(2, "0");
    const h = Math.floor(s / 3600), m = Math.floor(s / 60) % 60;
    return h ? h + ":" + pad(m) + ":" + pad(s % 60) : m + ":" + pad(s % 60);
}

function span(seconds) {
    const m = Math.round(seconds / 60), h = Math.floor(m / 60);
    return h >= 24 ? Math.floor(h / 24) + "d " + h % 24 + "h" : h ? h + "h " + m % 60 + "m" : m + "m";
}

// `ms` and `now` are both milliseconds since 1970.
function ago(ms, now) {
    const s = Math.max(0, (now - ms) / 1000);
    if (s < 60) return "now";
    if (s < 3600) return Math.floor(s / 60) + " min";
    if (s < 86400) return Math.floor(s / 3600) + " h";
    const d = Math.floor(s / 86400);
    return d + (d === 1 ? " day" : " days");
}

function bytes(n) {
    const u = ["KB", "MB", "GB", "TB"];
    let v = n / 1024, i = 0;
    while (v >= 1000 && i < u.length - 1) { v /= 1024; i++; }
    return (v >= 100 || i === 0 ? v.toFixed(0) : v.toFixed(1)) + " " + u[i];
}

const HINTS = ["code", "otp", "one-time", "one time", "passcode", "verification", "verify", "login", "log in", "sign in", "sign-in", "2fa", "bestätigung"];

// The login code in a message, or "".
function loginCode(text) {
    const low = text.toLowerCase();
    const hints = HINTS.map(h => low.indexOf(h)).filter(i => i >= 0);
    if (!hints.length) return "";
    const hint = Math.min(...hints);

    const tokens = [];
    const word = /[A-Za-z0-9]+/g;
    for (let m; (m = word.exec(text));) {
        const s = m.index, e = s + m[0].length, before = text[s - 1] || "", after = text[e] || "";
        // Prices, times, versions and addresses are not codes; "code:1234" is.
        const joined = "$€£#.,:/+@".includes(before) && before !== "" || ":/%@".includes(after) && after !== ""
            || (after === "." || after === ",") && /\d/.test(text[e + 1] || "");
        const label = before === ":" && !/\d/.test(text[s - 2] || "");
        tokens.push({ at: s, text: m[0], bad: joined && !label });
    }

    const found = [];
    for (let i = 0; i + 1 < tokens.length; i++) {
        const a = tokens[i], b = tokens[i + 1];
        if (/^\d{3}$/.test(a.text) && /^\d{3}$/.test(b.text) && b.at === a.at + 4 && !a.bad && !b.bad) found.push({ at: a.at, code: a.text + b.text });
    }
    for (const t of tokens) {
        const digits = /^\d{4,8}$/.test(t.text) && !/^(19|20)\d\d$/.test(t.text);
        const mixed = /^[A-Z0-9]{6,8}$/.test(t.text) && /\d/.test(t.text) && !/^\d+$/.test(t.text);
        if (!t.bad && (digits || mixed)) found.push({ at: t.at, code: t.text });
    }
    found.sort((a, b) => (a.code.length !== 6) - (b.code.length !== 6) || Math.abs(a.at - hint) - Math.abs(b.at - hint));
    return found.length ? found[0].code : "";
}

// 482913 -> 482 913
function spaced(code) {
    const half = Math.floor(code.length / 2);
    return code.length < 5 ? code : code.slice(0, half) + " " + code.slice(half);
}
