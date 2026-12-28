import QtQuick
import QtTest
import "../shell/logic/layout.js" as Layout
import "../shell/logic/color.js" as Color
import "../shell/logic/calc.js" as Calc
import "../shell/logic/words.js" as Words
import "../shell/logic/search.js" as Search
import "../shell/logic/usage.js" as Usage
import "../shell/logic/displays.js" as Displays
import "../shell/logic/alerts.js" as Alerts

TestCase {
    name: "logic"

    readonly property var islands: ["disk", "memory", "status", "pill", "apps", "ai"].map(k => ({ key: k, w: 100 }))

    function test_row_has_three_sides() {
        const items = ["a", "b", "c", "d"].map(k => ({ key: k, w: 100 }));
        const at = (width, sides) => Layout.row(items, width, 8, 10, sides).map(p => p.key + p.x).join(" ");
        compare(at(1000, { a: "left", d: "right" }), "a10 b396 c504 d890");
        compare(at(1000, { d: "left", a: "right" }), "d10 b396 c504 a890");
        // The middle gives way to a side that needs the space.
        compare(at(500, { a: "left", b: "left", c: "center", d: "right" }), "a10 b118 c226 d390");
    }
    function test_drop_joins_what_is_nearest() {
        const placed = Layout.row(["a", "b", "c"].map(k => ({ key: k, w: 100 })), 1000, 8, 10, { a: "left" });
        compare(Layout.drop(placed, "c", 180, 1000), { side: "left", before: "a" });
        compare(Layout.drop(placed, "c", 980, 1000), { side: "right", before: null });
        compare(Layout.drop(placed, "a", 420, 1000), { side: "center", before: null });
        compare(Layout.drop(placed, "a", 620, 1000), { side: "center", before: "c" });
    }
    function test_grow_leaves_the_far_side_alone() {
        const placed = Layout.row(["a", "b", "c"].map(k => ({ key: k, w: 100 })), 1000, 8, 10, { a: "left", c: "right" });
        compare(Layout.grow(placed, "a", 300, 0, 1000, 8, 10).map(p => p.key + p.x).join(" "), "a10 b450 c890");
        compare(Layout.grow(placed, "a", 500, 0, 1000, 8, 10).map(p => p.key + p.x).join(" "), "a10 b518 c890");
    }

    function screens() {
        const one = { rate: 60, scale: 1, transform: 0, on: true, mirror: "" };
        return [Object.assign({ name: "A", w: 1920, h: 1080, x: 0, y: 0 }, one), Object.assign({ name: "B", w: 2560, h: 1440, x: 1920, y: 0 }, one)];
    }
    function places(list) { return list.map(m => m.name + m.x + "," + m.y).join(" "); }
    function test_displays_snap() {
        compare(Displays.snap(screens(), "B", -2200, 40), { x: -2560, y: 0 });
        compare(Displays.snap(screens(), "B", 1700, -300), { x: 1920, y: -360 });
        compare(places(Displays.change(screens(), "B", Displays.snap(screens(), "B", -2200, 40))), "A2560,0 B0,0");
        compare(places(Displays.change(screens(), "B", Displays.snap(screens(), "B", -300, 1000))), "A320,0 B0,1080");
    }
    function test_displays_stay_side_by_side() {
        compare(places(Displays.change(screens(), "A", { scale: 1.5 })), "A0,0 B1280,0");
        compare(places(Displays.change(screens(), "A", { transform: 1 })), "A0,0 B1080,0");
        // The one that was off comes back where another is by now.
        const off = Displays.change(screens(), "A", { on: false });
        compare(places(off.filter(m => m.on)), "B0,0");
        compare(places(Displays.change(off, "A", { on: true })), "A0,0 B1920,0");
        const mirrored = Displays.change(screens(), "B", { mirror: "A" });
        compare(Displays.change(mirrored, "A", { on: false })[1].mirror, "");
    }
    function test_displays_scales() {
        const all = Displays.scales(1920, 1080);
        for (const s of [1, 1.25, 1.5, 2]) verify(all.includes(s), s);
        verify(!all.includes(1.1));
        compare(Displays.nearest(all, 1.24), 1.25);
        compare(Displays.mode("2560x1440@59.95Hz"), { w: 2560, h: 1440, rate: 59.95 });
        compare(Displays.mode("preferred"), null);
    }
    function test_displays_file() {
        compare(Displays.rule(screens()[1]), 'hl.monitor({ output = "B", mode = "2560x1440@60", position = "1920x0", scale = 1, transform = 0, mirror = "", disabled = false })');
        verify(!Displays.file(screens()).includes("disabled = true"));
        const text = Displays.file(Displays.change(screens(), "A", { on: false }));
        // Only when another one is there.
        verify(text.indexOf("if other then") < text.indexOf('output = "A", disabled = true'));
        verify(Displays.rule(Object.assign(screens()[0], { name: 'x" })' })).includes('output = "x\\" })"'));
    }

    function test_row_is_centred() {
        const r = Layout.row(islands, 1000, 8);
        compare(r[0].x, Math.round((1000 - 640) / 2));
        compare(r[5].x + r[5].w, 820);
    }

    function test_neighbours_make_room() {
        const g = Layout.grow(Layout.row(islands, 1920, 8), "pill", 456, 0.5, 1920, 8, 8);
        for (let i = 1; i < g.length; i++) compare(g[i].x, g[i - 1].x + g[i - 1].w + 8);
        compare(g.find(p => p.key === "pill").w, 456);
        verify(Layout.grow(Layout.row(islands, 700, 8), "pill", 456, 0.5, 700, 8, 8).every(p => p.x >= 8 && p.x + p.w <= 692));
    }

    function test_narrow_screens_drop_widgets_first() {
        const left = Layout.fit(islands, 450, 8, 8, ["pill", "apps", "status"]).map(i => i.key);
        compare(left, ["status", "pill", "apps", "ai"].slice(0, left.length));
        verify(["pill", "apps", "status"].every(k => left.includes(k)));
        compare(Layout.fit(islands, 100, 8, 8, ["pill"]).length, 1);
    }

    function test_switcher_fits_any_number() {
        for (let n = 1; n < 60; n++) {
            const g = Layout.grid(n, 1620, 767, 32);
            verify(g.cols * g.w <= 1621 && Math.ceil(n / g.cols) * g.h <= 768, n);
        }
        compare([1, 2, 3, 4, 5, 6, 7, 8].map(n => Layout.grid(n, 1619, 767, 32).cols), [1, 2, 3, 2, 3, 3, 4, 4]);
    }

    function test_accent() {
        const grey = Array(8).fill(Qt.color("#404040"));
        compare(Color.accent(grey), null);
        compare(Color.accent([]), null);
        const h = Color.hsl(Color.accent(grey.concat([Qt.color("#d05070"), Qt.color("#d05070"), Qt.color("#3060c0")]))).h;
        verify(h > 0.9 || h < 0.06, h);
        for (let i = 0; i < 24; i++) verify(Color.contrast(Color.vivid(Qt.hsla(i / 24, 0.9, 0.4, 1)), Qt.color("#131318")) >= 4.9);
        compare(Color.parse("hello"), null);
        verify(Qt.colorEqual(Color.parse(" #2f7cf6 "), "#2f7cf6"));
    }

    function test_calculator_data() {
        return [["2*(3+4)", "14"], ["15% of 80", "12"], ["sqrt(16)+1", "5"], ["2^3^2", "512"], ["-2^2", "-4"], ["1-0.9-0.1", "0"], ["0.1+0.2", "0.3"],
            ["2(3)", "6"], ["42", null], ["hello", null], ["2+", null], ["1/0", null], ["(".repeat(200) + "1", null], ["constructor(1)", null]]
            .map(d => ({ tag: d[0].slice(0, 20), src: d[0], out: d[1] }));
    }
    function test_calculator(d) {
        const v = Calc.evaluate(d.src);
        compare(v === null ? null : Calc.show(v), d.out);
    }

    function test_entries_data() {
        return [["Dentist 3pm", "Dentist", "2026-12-24", 900], ["Dentist at 3 pm tomorrow", "Dentist", "2026-12-25", 900], ["Call Sam on Friday", "Call Sam", "2026-12-25", -1],
            ["lunch 13:00", "lunch", "2026-12-24", 780], ["Buy 2 tickets", "Buy 2 tickets", "2026-12-24", -1], ["Gym thursday 7.30", "Gym", "2026-12-31", 450]]
            .map(d => ({ tag: d[0], title: d[1], day: d[2], minutes: d[3] }));
    }
    function test_entries(d) {
        const e = Words.entry(d.tag, new Date(2026, 11, 24));
        compare(e.title, d.title);
        compare(e.day, d.day);
        compare(e.minutes, d.minutes);
    }
    function test_an_entry_needs_a_title() {
        compare(Words.entry("15:00", new Date()), null);
        compare(Words.entry("  ", new Date()), null);
    }

    function test_durations_data() {
        return [["25", 1500], ["10m", 600], ["1h 30m", 5400], ["90s", 90], ["1:30", 90], ["5 min", 300], ["0", 0], ["abc", 0], ["1.5h", 5400], ["2,5 min", 150], ["999h", 0], ["1h30", 0], ["", 0]]
            .map(d => ({ tag: d[0] || "empty", src: d[0], out: d[1] }));
    }
    function test_durations(d) { compare(Words.duration(d.src), d.out); }

    function test_login_codes_data() {
        return [["Your verification code is 482913", "482913"], ["482 913 is your login code", "482913"], ["G-123456 is your code", "123456"], ["Code: AB12CD", "AB12CD"],
            ["Your code:4821", "4821"], ["Order 482913 has shipped", ""], ["Your code expires in 2026", ""], ["Use code SAVE and pay $1234", ""], ["", ""]]
            .map(d => ({ tag: d[0] || "empty", src: d[0], out: d[1] }));
    }
    function test_login_codes(d) { compare(Words.loginCode(d.src), d.out); }

    function test_words() {
        compare(Words.spaced("482913"), "482 913");
        compare(Words.spaced("1234"), "1234");
        compare(Words.countdown(3725), "1:02:05");
        compare(Words.countdown(65), "1:05");
        compare(Words.bytes(28991029248), "27.0 GB");
        compare(Words.ago(0, 59000), "now");
        compare(Words.ago(0, 86400000), "1 day");
    }

    function test_search_ranks() {
        const apps = ["Visual Studio Code", "Discord", "Disk Cleanup", "Microsoft Edge", "Settings", "Źródło", "Steam", "Steam Support Center"];
        const best = q => apps.map(n => [Search.score(q, n), n]).filter(x => x[0] >= 0).sort((a, b) => b[0] - a[0]).map(x => x[1])[0];
        compare(best("disc"), "Discord");
        compare(best("vsc"), "Visual Studio Code");
        compare(best("code"), "Visual Studio Code");
        compare(best("zrodlo"), "Źródło");
        compare(best("edge mic"), "Microsoft Edge");
        compare(best("dscrd"), "Discord");
        compare(best("steam"), "Steam");
        compare(best("qqq"), undefined);
        compare(best(""), undefined);
    }
    function test_addresses() {
        compare(Search.address("github.com/x"), "https://github.com/x");
        compare(Search.address("file.txt"), "");
        compare(Search.address("two words.com"), "");
        compare(Search.shortcut("yt lo fi").url, "https://www.youtube.com/results?search_query=lo%20fi");
        compare(Search.shortcut("constructor x"), null);
        compare(Search.shortcut("yt"), null);
    }

    function test_limits() {
        const w = { label: "", used: 80, resetsAt: 1000, length: 1000 };
        compare(Usage.current(w, 1000).used, 0);
        compare(Usage.gone(w, 500), 0.5);
        compare(Usage.runsOut(w, 500), 125);
        compare(Usage.runsOut(Object.assign({}, w, { used: 20 }), 500), -1);
        compare(Usage.main([w, { label: "Opus", used: 99, resetsAt: 1000, length: 1000 }], 0).used, 80);
        compare(Usage.main([], 0), null);
    }

    function test_battery_steps() {
        compare(Alerts.batteryStep(100), 101);
        compare(Alerts.batteryStep(21), 101);
        compare(Alerts.batteryStep(20), 20);
        compare(Alerts.batteryStep(11), 15);
        compare(Alerts.batteryStep(10), 10);
        compare(Alerts.batteryStep(2), 5);
        compare(Alerts.batteryStep(0), 1);
    }

    function test_alert_sounds() {
        compare(Alerts.soundPath("bell"), "/usr/share/sounds/freedesktop/stereo/bell.oga");
        compare(Alerts.soundPath("missing"), "/usr/share/sounds/freedesktop/stereo/message.oga");
        verify(Alerts.silent(true, {}, "App", "Title"));
        verify(Alerts.silent(false, { "x-canonical-private-synchronous": "layout" }, "App", "Title"));
        verify(Alerts.silent(false, { "synchronous": "kbd" }, "App", "Title"));
        verify(Alerts.silent(false, { "suppress-sound": true }, "App", "Title"));
        verify(Alerts.silent(false, {}, "Keyboard Layout", "US"));
        verify(Alerts.silent(false, {}, "Hyprland", "Keyboard layout: English (US)"));
        verify(!Alerts.silent(false, {}, "Discord", "Alex"));
        verify(!Alerts.silent(false, { "suppress-sound": false }, "Mail", "Re: keyboard layout tips"));
        verify(!Alerts.silent(false, null, "Signal", "Hi"));
    }
}
