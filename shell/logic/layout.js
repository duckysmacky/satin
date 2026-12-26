.pragma library

// Where the islands of a screen are, from left to right. items: [{ key, w }], sides: { key: "left" | "right" }.
// The others are centred as a whole, and give way when a side needs the space.
function row(items, width, gap, margin, sides) {
    const side = i => sides?.[i.key] ?? "center";
    const total = list => list.reduce((s, i) => s + i.w + gap, -gap);
    const [left, center, right] = ["left", "center", "right"].map(s => items.filter(i => side(i) === s));
    const edge = margin ?? 0;
    const from = edge + (left.length ? total(left) + gap : 0);
    const to = width - edge - (right.length ? total(right) + gap : 0);
    const middle = Math.max(Math.min(Math.round((width - total(center)) / 2), to - total(center)), from);

    const out = [];
    for (const [list, start] of [[left, edge], [center, middle], [right, to + gap]]) {
        let x = start;
        for (const i of list) {
            out.push({ key: i.key, x: x, w: i.w, side: side(i) });
            x += i.w + gap;
        }
    }
    return out;
}

// An island was let go with its middle at x: it joins the side of whatever is nearest, be it another island or
// the free middle or edge of the screen. `before` is the island it follows there, or null.
function drop(placed, key, x, width) {
    const others = placed.filter(p => p.key !== key);
    const spots = [
        { side: "left", away: x }, { side: "center", away: Math.abs(x - width / 2) }, { side: "right", away: width - x },
        ...others.map(p => ({ side: p.side, away: Math.max(p.x - x, x - p.x - p.w, 0) })),
    ];
    const side = spots.reduce((a, b) => b.away < a.away ? b : a).side;
    return { side: side, before: others.filter(p => p.side === side && p.x + p.w / 2 < x).pop()?.key ?? null };
}

// One island takes a different width and the others make room where they have to. `hold` is the point of it that stays put:
// 0 the left edge, 1 the right one. Whoever no longer fits is left out.
function grow(placed, key, w, hold, width, gap, margin) {
    const at = placed.findIndex(p => p.key === key);
    if (at < 0) return placed;

    const old = placed[at];
    const last = Math.max(width - margin - w, margin);
    const grown = { key: key, w: w, x: Math.min(Math.max(Math.round(old.x + (old.w - w) * hold), margin), last) };
    const out = [grown];

    let x = grown.x;
    for (let i = at - 1; i >= 0; i--) {
        x = Math.min(placed[i].x, x - gap - placed[i].w);
        if (x < margin) break;
        out.unshift({ key: placed[i].key, x: x, w: placed[i].w });
    }

    x = grown.x + w + gap;
    for (let i = at + 1; i < placed.length; i++) {
        x = Math.max(placed[i].x, x);
        if (x + placed[i].w > width - margin) break;
        out.push({ key: placed[i].key, x: x, w: placed[i].w });
        x += placed[i].w + gap;
    }
    return out;
}

// Which islands stay when the screen is too narrow: the ones furthest from the pill go first, `fixed` never do.
function fit(items, width, gap, margin, fixed) {
    const out = items.slice();
    const room = () => out.reduce((s, i) => s + i.w + gap, -gap) <= width - 2 * margin;
    while (!room()) {
        const pill = out.findIndex(i => i.key === "pill");
        let far = -1;
        out.forEach((i, n) => {
            if (!fixed.includes(i.key) && (far < 0 || Math.abs(n - pill) > Math.abs(far - pill))) far = n;
        });
        if (far < 0) break;
        out.splice(far, 1);
    }
    return out;
}

// Columns and tile width of the window switcher: tiles as large as possible, rather wide than tall, full rows.
function grid(n, roomW, roomH, head) {
    n = Math.max(n, 1);
    const tile = cols => Math.min(roomW / cols, 330, (roomH / Math.ceil(n / cols) - head) * 1.6);
    const most = Math.max(...Array.from({ length: Math.min(n, 9) }, (_, i) => tile(i + 1)));
    let best = 1, least = Infinity;
    for (let cols = 1; cols <= Math.min(n, 9); cols++) {
        if (tile(cols) <= most - 0.5) continue;
        const rows = Math.ceil(n / cols);
        const wide = cols * most / (rows * (most / 1.6 + head));
        const cost = Math.abs(Math.log(wide / 2.2)) + 0.3 * (cols * rows - n);
        if (cost < least) { least = cost; best = cols; }
    }
    return { cols: best, w: most, h: most / 1.6 + head };
}

function move(list, from, to) {
    const out = list.slice();
    if (from !== to && from >= 0 && from < out.length && to >= 0 && to < out.length)
        out.splice(to, 0, out.splice(from, 1)[0]);
    return out;
}
