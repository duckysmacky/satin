.pragma library

// Monitors as { name, w, h, rate, x, y, scale, transform, on, mirror }: w and h in pixels, x and y in the layout.

function size(m) {
    const turned = m.transform % 2 === 1;
    return { w: Math.round((turned ? m.h : m.w) / m.scale), h: Math.round((turned ? m.w : m.h) / m.scale) };
}
// Those that have a place of their own.
function placed(list) { return list.filter(m => m.on && !m.mirror); }

function overlap(a, b) {
    const s = size(a), t = size(b);
    return a.x < b.x + t.w && b.x < a.x + s.w && a.y < b.y + t.h && b.y < a.y + s.h;
}
function touch(a, b) {
    const s = size(a), t = size(b);
    const across = Math.min(a.x + s.w, b.x + t.w) - Math.max(a.x, b.x), down = Math.min(a.y + s.h, b.y + t.h) - Math.max(a.y, b.y);
    return across === 0 && down > 0 || down === 0 && across > 0;
}

// Hyprland only takes scales that leave whole pixels; it counts in steps of 1/120.
function scales(w, h) {
    const out = [];
    for (let k = 60; k <= 360; k++) if (w * 120 % k === 0 && h * 120 % k === 0) out.push(k / 120);
    return out;
}
function nearest(list, v) { return list.reduce((a, b) => Math.abs(b - v) < Math.abs(a - v) ? b : a, list[0] ?? 1); }

// "2560x1440@59.95Hz" as { w, h, rate }.
function mode(s) {
    const m = /^(\d+)x(\d+)@([\d.]+)/.exec(s);
    return m ? { w: Number(m[1]), h: Number(m[2]), rate: Number(m[3]) } : null;
}

// The place next to another monitor that is nearest to x, y, with edges in line when they nearly are.
function snap(list, name, x, y) {
    const own = Object.assign({}, list.find(m => m.name === name));
    const others = placed(list).filter(m => m.name !== name), s = size(own);
    const spots = [];
    const line = (v, a, b, len, other) => {
        v = Math.min(Math.max(v, a - len + 1), b - 1);
        for (const to of [a, b - len, a + Math.round((other - len) / 2)]) if (Math.abs(v - to) < 90) return to;
        return Math.round(v);
    };
    for (const o of others) {
        const t = size(o);
        for (const nx of [o.x - s.w, o.x + t.w]) spots.push({ x: nx, y: line(y, o.y, o.y + t.h, s.h, t.h) });
        for (const ny of [o.y - s.h, o.y + t.h]) spots.push({ x: line(x, o.x, o.x + t.w, s.w, t.w), y: ny });
    }
    const free = spots.filter(p => !others.some(o => overlap(Object.assign({}, own, p), o)));
    const far = p => (p.x - x) * (p.x - x) + (p.y - y) * (p.y - y);
    return free.reduce((a, b) => !a || far(b) < far(a) ? b : a, null) ?? { x: own.x, y: own.y };
}

// Changes a monitor. What was right of it or below it moves along, and the layout starts at 0, 0 again.
function change(list, name, patch) {
    const old = list.find(m => m.name === name), was = size(old);
    let out = list.map(m => m.name === name ? Object.assign({}, m, patch) : Object.assign({}, m));
    const now = size(out.find(m => m.name === name));
    if (patch.x === undefined && patch.y === undefined)
        for (const m of out) {
            if (m.name === name) continue;
            if (m.x >= old.x + was.w) m.x += now.w - was.w;
            else if (m.y >= old.y + was.h) m.y += now.h - was.h;
        }
    // There is nothing left to show the same as.
    const gone = out.filter(m => !m.on || m.mirror).map(m => m.name);
    for (const m of out) if (gone.includes(m.mirror)) m.mirror = "";
    return settle(out);
}
function settle(list) {
    const own = placed(list);
    if (!own.length) return list;
    const near = [own[0]];
    for (let grew = true; grew;) {
        grew = false;
        for (const m of own) if (!near.includes(m) && near.some(n => touch(m, n))) { near.push(m); grew = true; }
    }
    // Something lies apart or on top of another: side by side is always right.
    if (near.length < own.length || own.some((a, i) => own.some((b, k) => k > i && overlap(a, b)))) {
        let x = 0;
        for (const m of own.slice().sort((a, b) => a.x - b.x)) { m.x = x; m.y = 0; x += size(m).w; }
    }
    const left = Math.min(...own.map(m => m.x)), top = Math.min(...own.map(m => m.y));
    for (const m of own) { m.x -= left; m.y -= top; }
    return list;
}

function quote(s) { return "\"" + String(s).replace(/[\\"]/g, "\\$&") + "\""; }
function rule(m) {
    if (!m.on) return `hl.monitor({ output = ${quote(m.name)}, disabled = true })`;
    return `hl.monitor({ output = ${quote(m.name)}, mode = "${m.w}x${m.h}@${m.rate}", position = "${m.x}x${m.y}", scale = ${Number(m.scale.toFixed(6))}, transform = ${m.transform}, `
        + `mirror = ${quote(m.mirror)}, disabled = false })`;
}
// For the start of Hyprland. A monitor only stays off while another one is plugged in.
function file(list) {
    const off = list.filter(m => !m.on);
    const out = ["-- Written by Satin (Settings > Displays).", ...list.filter(m => m.on).map(rule)];
    if (off.length) out.push(
        `local off = { ${off.map(m => `[${quote(m.name)}] = true`).join(", ")} }`,
        `local p, other = io.popen("grep -l '^connected' /sys/class/drm/card*-*/status 2>/dev/null"), false`,
        `for path in p:lines() do`,
        `    local name = path:match("card%d+%-(.+)/status$")`,
        `    if name and not off[name] then other = true end`,
        `end`,
        `p:close()`,
        `if other then`, ...off.map(m => "    " + rule(m)), `end`);
    return out.join("\n") + "\n";
}
