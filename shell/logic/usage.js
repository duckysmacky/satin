.pragma library

// A limit as of now: after its reset nothing of it is used. Times are Unix seconds.
function current(w, now) {
    return w.resetsAt > 0 && now >= w.resetsAt ? Object.assign({}, w, { used: 0 }) : w;
}

// The one limit that stands for the whole account: the fullest, and rather one on everything than on a single model.
function main(windows, now) {
    const whole = windows.filter(w => !w.label);
    return (whole.length ? whole : windows).map(w => current(w, now)).reduce((a, b) => (!a || b.used > a.used ? b : a), null);
}

// How much of its time has gone by, 0-1, or -1 when that is not known.
function gone(w, now) {
    const left = w.resetsAt - now;
    return w.length > 0 && left > 0 && left <= w.length ? 1 - left / w.length : -1;
}

// In how many seconds it is used up at this pace, or -1 when it lasts until the reset.
function runsOut(w, now) {
    const left = w.resetsAt - now, past = w.length - left;
    // The first moments of a limit say little about the rest.
    if (left <= 0 || past <= w.length / 20 || w.used <= 1) return -1;
    const empty = (100 - w.used) * past / w.used;
    return empty < left ? Math.max(empty, 0) : -1;
}
