.pragma library

function lin(c) { return c <= 0.04045 ? c / 12.92 : Math.pow((c + 0.055) / 1.055, 2.4); }
function luminance(c) { return 0.2126 * lin(c.r) + 0.7152 * lin(c.g) + 0.0722 * lin(c.b); }

function contrast(a, b) {
    const x = luminance(a), y = luminance(b);
    return (Math.max(x, y) + 0.05) / (Math.min(x, y) + 0.05);
}

function mix(a, b, t) {
    return Qt.rgba(a.r + (b.r - a.r) * t, a.g + (b.g - a.g) * t, a.b + (b.b - a.b) * t, a.a + (b.a - a.a) * t);
}

function hsl(c) {
    const mx = Math.max(c.r, c.g, c.b), mn = Math.min(c.r, c.g, c.b), l = (mx + mn) / 2, d = mx - mn;
    if (d < 1e-5) return { h: 0, s: 0, l: l };
    const s = d / Math.max(1 - Math.abs(2 * l - 1), 1e-5);
    let h = mx === c.r ? ((c.g - c.b) / d + 6) % 6 : mx === c.g ? (c.b - c.r) / d + 2 : (c.r - c.g) / d + 4;
    return { h: h / 6, s: Math.min(s, 1), l: l };
}

// Same hue, in the range where it works as an accent on dark glass.
function vivid(c) {
    const v = hsl(c);
    let out = Qt.hsla(v.h, Math.min(Math.max(v.s, 0.55), 0.85), Math.min(Math.max(v.l, 0.58), 0.68), 1);
    const dark = Qt.rgba(0.075, 0.075, 0.094, 1), white = Qt.rgba(1, 1, 1, 1);
    for (let i = 0; i < 8 && contrast(out, dark) < 5; i++) out = mix(out, white, 0.08);
    return out;
}

// The hue most of a picture has, weighted towards colours that read as colours. `colors` come from a quantizer that
// gives every one of them the same share of the picture. Null for a grey one.
function accent(colors) {
    const bins = Array.from({ length: 36 }, () => ({ w: 0, r: 0, g: 0, b: 0 }));
    for (const c of colors) {
        const v = hsl(c), k = v.s * Math.pow(1 - Math.abs(2 * v.l - 1), 0.7);
        if (k < 0.06) continue;
        const b = bins[Math.floor(v.h * 36) % 36];
        b.w += k; b.r += c.r * k; b.g += c.g * k; b.b += c.b * k;
    }
    const around = i => bins[i].w + 0.6 * (bins[(i + 1) % 36].w + bins[(i + 35) % 36].w);
    let best = 0;
    for (let i = 1; i < 36; i++) if (around(i) > around(best)) best = i;
    const b = bins[best];
    if (b.w < colors.length * 0.004 || b.w === 0) return null;
    return vivid(Qt.rgba(b.r / b.w, b.g / b.w, b.b / b.w, 1));
}

// `#rgb`, `#rrggbb` as a colour, or null.
function parse(text) {
    const t = String(text).trim();
    return /^#([0-9a-f]{3}|[0-9a-f]{6})$/i.test(t) ? Qt.color(t) : null;
}
