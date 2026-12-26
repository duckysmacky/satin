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

function silent(transient, hints, app, title) {
    const h = hints || {};
    if (transient || h["x-canonical-private-synchronous"] || h["synchronous"] || h["suppress-sound"]) return true;
    return /keyboard\s*layout/i.test(app || "") || /^keyboard\s*layout\b/i.test(title || "");
}
