.pragma library

const FUNCS = { sqrt: Math.sqrt, sin: Math.sin, cos: Math.cos, tan: Math.tan, ln: Math.log, log: Math.log10, abs: Math.abs, round: Math.round };
const CONSTS = { pi: Math.PI, e: Math.E };

// `2*(3+4)`, `sqrt(2)`, `15% of 80`. Null when it is not a calculation.
function evaluate(src) {
    const s = String(src).trim().replace(/=+$/, "").replace(/,/g, ".").replace(/×/g, "*").replace(/÷/g, "/")
        .replace(/ of /g, "*").replace(/\s+/g, "");
    if (!/\d|pi/.test(s) || /^[\d.]+$/.test(s)) return null;

    let i = 0, depth = 0;
    const fail = () => { throw 0; };
    const eat = c => s[i] === c && ++i > 0;

    function sum() {
        if (++depth > 64) fail();
        let v = product();
        for (;;) {
            if (eat("+")) v += product();
            else if (eat("-")) v -= product();
            else { depth--; return v; }
        }
    }
    function product() {
        let v = unary();
        for (;;) {
            if (eat("*")) v *= unary();
            else if (eat("/")) v /= unary();
            else if (s[i] === "(") v *= unary();
            else return v;
        }
    }
    function unary() {
        let neg = false;
        while (s[i] === "-" || s[i] === "+") neg = neg !== (s[i++] === "-");
        const v = power();
        return neg ? -v : v;
    }
    function power() {
        let b = atom();
        while (eat("%")) b /= 100;
        if (eat("^")) {
            if (++depth > 64) fail();
            b = Math.pow(b, unary());
            depth--;
        }
        return b;
    }
    function atom() {
        if (eat("(")) {
            const v = sum();
            return eat(")") ? v : fail();
        }
        const num = /^(\d+\.?\d*|\.\d+)/.exec(s.slice(i));
        if (num) { i += num[0].length; return parseFloat(num[0]); }

        const word = /^[a-z]+/i.exec(s.slice(i));
        if (!word) fail();
        i += word[0].length;
        const name = word[0].toLowerCase();
        if (CONSTS[name] !== undefined) return CONSTS[name];
        if (!FUNCS[name] || !eat("(")) fail();
        const v = sum();
        return eat(")") ? FUNCS[name](v) : fail();
    }

    try {
        const v = sum();
        return i === s.length && isFinite(v) ? v : null;
    } catch (e) {
        return null;
    }
}

function show(v) {
    return Number.isInteger(v) && Math.abs(v) < 1e15 ? String(v) : String(parseFloat(v.toFixed(10)) || 0);
}
