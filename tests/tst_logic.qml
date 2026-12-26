import QtQuick
import QtTest
import "../shell/logic/layout.js" as Layout
import "../shell/logic/color.js" as Color
import "../shell/logic/calc.js" as Calc
import "../shell/logic/words.js" as Words
import "../shell/logic/search.js" as Search
import "../shell/logic/usage.js" as Usage

TestCase {
    name: "logic"

    readonly property var islands: ["disk", "memory", "status", "pill", "apps", "ai"].map(k => ({ key: k, w: 100 }))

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
}
