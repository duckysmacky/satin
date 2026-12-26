pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick
import qs.config
import "../logic/words.js" as Words

// To-dos and events. Both are plain lists in a file of the state folder.
Singleton {
    id: root

    readonly property var todos: data.todos      // [{ text, done }]
    readonly property var events: data.events    // [{ title, day, minutes }], minutes is -1 for the whole day
    readonly property int undone: todos.filter(t => !t.done).length
    readonly property var next: {
        const now = Clock.now, at = now.getHours() * 60 + now.getMinutes();
        return on(Clock.today).find(e => e.minutes >= at && e.minutes - at <= 30) ?? null;
    }

    function on(day) { return events.filter(e => e.day === day).sort((a, b) => a.minutes - b.minutes); }

    // "Dentist 3pm" becomes an event; without a day in it, it is on the given one.
    function add(text, day) {
        const e = Words.entry(text, Clock.now);
        if (!e) return false;
        if (e.day === Clock.today) e.day = day;
        data.events = [...events, e];
        return true;
    }
    function remove(event) { data.events = events.filter(e => e !== event); }

    function addTodo(text) { if (text.trim()) data.todos = [{ text: text.trim(), done: false }, ...todos]; }
    function tick(i) { data.todos = todos.map((t, n) => n === i ? { text: t.text, done: !t.done } : t); }
    function removeTodo(i) { data.todos = todos.filter((t, n) => n !== i); }

    FileView {
        id: file
        path: Config.state + "/agenda.json"
        blockLoading: true
        printErrors: false
        onAdapterUpdated: writeAdapter()
        JsonAdapter {
            id: data
            property var todos: []
            property var events: []
        }
    }
}
