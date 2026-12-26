.pragma library

// A row of islands, centred as a whole. items: [{ key, w }]
function row(items, width, gap) {
    const total = items.reduce((s, i) => s + i.w + gap, -gap);
    let x = Math.round((width - total) / 2);
    return items.map(i => {
        const placed = { key: i.key, x: x, w: i.w };
        x += i.w + gap;
        return placed;
    });
}

// One island takes a different width and the others make room. `hold` is the point of it that stays put:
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
        x -= gap + placed[i].w;
        if (x < margin) break;
        out.unshift({ key: placed[i].key, x: x, w: placed[i].w });
    }

    x = grown.x + w + gap;
    for (let i = at + 1; i < placed.length; i++) {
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
