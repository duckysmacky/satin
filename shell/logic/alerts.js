.pragma library

const SOUND_DIR = "/usr/share/sounds/freedesktop/stereo/";

const SOUNDS = [
    { key: "message", name: "Message" },
    { key: "message-new-instant", name: "Instant" },
    { key: "bell", name: "Bell" },
    { key: "complete", name: "Chime" },
    { key: "dialog-information", name: "Soft" },
    { key: "dialog-warning", name: "Alert" },
    { key: "device-added", name: "Ping" },
];

function soundPath(key) {
    const s = SOUNDS.find(i => i.key === key) || SOUNDS[0];
    return SOUND_DIR + s.key + ".oga";
}

const BATTERY = [20, 15, 10, 5, 1];

// The lowest warning level this charge has reached, or 101 above all of them.
function batteryStep(percent) {
    return BATTERY.filter(l => percent <= l).pop() || 101;
}

function silent(transient, hints, app, title) {
    const h = hints || {};
    if (transient || h["x-canonical-private-synchronous"] || h["synchronous"] || h["suppress-sound"]) return true;
    return /keyboard\s*layout/i.test(app || "") || /^keyboard\s*layout\b/i.test(title || "");
}
