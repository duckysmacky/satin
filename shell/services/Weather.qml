pragma Singleton

import Quickshell
import QtQuick
import qs.config

// Open-Meteo. The coordinates of the chosen town are all that is sent.
Singleton {
    id: root

    property var now: null        // { temp, feels, wind, humidity, sky, day }
    property var hours: []        // [{ time, temp, rain, sky, day }]
    property var days: []         // [{ day, low, high, sky }]
    readonly property bool ready: now !== null
    readonly property string where: Config.weather.latitude + "," + Config.weather.longitude
    onWhereChanged: load()

    function degrees(t) { return Math.round(Config.weather.fahrenheit ? t * 1.8 + 32 : t) + "\u00b0"; }
    function sky(code) { return code === 0 ? "clear" : code <= 2 ? "partly" : code === 3 ? "cloudy" : code <= 48 ? "fog" : code >= 95 ? "storm" : code >= 71 && code <= 77 || code === 85 || code === 86 ? "snow" : "rain"; }
    function words(s) { return { clear: "Clear", partly: "Partly cloudy", cloudy: "Cloudy", fog: "Fog", storm: "Storm", snow: "Snow", rain: "Rain" }[s]; }
    function emoji(s, day) { return { clear: day ? "\u2600\ufe0f" : "\ud83c\udf19", partly: day ? "\u26c5" : "\u2601\ufe0f", cloudy: "\u2601\ufe0f", fog: "\ud83c\udf2b\ufe0f", rain: "\ud83c\udf27\ufe0f", snow: "\ud83c\udf28\ufe0f", storm: "\u26c8\ufe0f" }[s]; }

    function get(url, done) {
        const r = new XMLHttpRequest();
        r.onreadystatechange = () => {
            if (r.readyState !== XMLHttpRequest.DONE) return;
            let v = null;
            try { if (r.status === 200) v = JSON.parse(r.responseText); } catch (e) {}
            done(v);
        };
        r.open("GET", url);
        r.send();
    }
    function load() {
        const w = Config.weather;
        if (!Config.ready || !w.town) { now = null; return; }
        get(`https://api.open-meteo.com/v1/forecast?latitude=${w.latitude}&longitude=${w.longitude}&timezone=auto&forecast_days=6`
            + "&current=temperature_2m,apparent_temperature,relative_humidity_2m,wind_speed_10m,weather_code,is_day"
            + "&hourly=temperature_2m,precipitation_probability,weather_code,is_day&daily=weather_code,temperature_2m_max,temperature_2m_min", v => {
            // Offline: keep what is known and try again soon.
            timer.interval = v ? 1200000 : 60000;
            if (!v) return;
            const c = v.current, h = v.hourly, d = v.daily;
            now = { temp: c.temperature_2m, feels: c.apparent_temperature, wind: c.wind_speed_10m, humidity: c.relative_humidity_2m, sky: sky(c.weather_code), day: c.is_day === 1 };
            const from = Math.max(0, h.time.findIndex(t => t.slice(0, 13) === c.time.slice(0, 13)));
            hours = Array.from({ length: 7 }, (_, i) => from + i * 2).filter(i => i < h.time.length)
                .map(i => ({ time: h.time[i].slice(11), temp: h.temperature_2m[i], rain: h.precipitation_probability[i], sky: sky(h.weather_code[i]), day: h.is_day[i] === 1 }));
            days = d.time.slice(0, 5).map((t, i) => ({ day: t, low: d.temperature_2m_min[i], high: d.temperature_2m_max[i], sky: sky(d.weather_code[i]) }));
        });
    }
    // done gets [{ name, about, latitude, longitude }]
    function towns(query, done) {
        get("https://geocoding-api.open-meteo.com/v1/search?count=5&name=" + encodeURIComponent(query),
            v => done((v?.results ?? []).map(t => ({ name: t.name, about: [t.admin1, t.country].filter(x => x).join(", "), latitude: t.latitude, longitude: t.longitude }))));
    }

    Timer { id: timer; interval: 1200000; running: true; repeat: true; triggeredOnStart: true; onTriggered: root.load() }
}
