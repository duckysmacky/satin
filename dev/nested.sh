#!/usr/bin/env bash
# Runs a command inside a nested Hyprland that is cut off from the live session.
#   dev/nested.sh start [WxH ...]   start it, with one headless output per size (default 1920x1080);
#                                   NESTED_CONFIG=file uses another config than nested.lua
#   dev/nested.sh run CMD...        run something inside it
#   dev/nested.sh stop
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
state="${XDG_RUNTIME_DIR:?}/satin-nested"

case "${1:-}" in
start)
    shift
    [ -e "$state/pid" ] && kill -0 "$(cat "$state/pid")" 2>/dev/null && { echo "already running"; exit 0; }
    mkdir -p "$state"
    before="$(ls "$XDG_RUNTIME_DIR/hypr")"

    # NO_SD_*: a nested Hyprland would otherwise overwrite WAYLAND_DISPLAY of the whole user session.
    setsid env HYPRLAND_NO_SD_VARS=1 HYPRLAND_NO_SD_NOTIFY=1 HYPRLAND_NO_SD_TARGET=1 \
        dbus-run-session -- bash -c 'echo "$DBUS_SESSION_BUS_ADDRESS" > "$0/bus"; echo $$ > "$0/pid"; exec Hyprland -c "$1"' \
        "$state" "${NESTED_CONFIG:-$here/nested.lua}" > "$state/log" 2>&1 < /dev/null &

    for _ in $(seq 50); do
        sig="$(comm -13 <(sort <<< "$before") <(ls "$XDG_RUNTIME_DIR/hypr" | sort) | head -1)"
        [ -n "$sig" ] && [ -S "$XDG_RUNTIME_DIR/hypr/$sig/.socket.sock" ] && break
        sleep 0.1
    done
    [ -n "$sig" ] || { echo "did not start, see $state/log" >&2; exit 1; }
    echo "$sig" > "$state/sig"
    sleep 0.5
    sed -n 2p "$XDG_RUNTIME_DIR/hypr/$sig/hyprland.lock" > "$state/display"

    n=0
    for size in "${@:-1920x1080}"; do
        n=$((n + 1))
        HYPRLAND_INSTANCE_SIGNATURE="$sig" hyprctl eval "hl.monitor({ output = \"T$n\", mode = \"$size\", position = \"auto\", scale = 1 })" > /dev/null
        HYPRLAND_INSTANCE_SIGNATURE="$sig" hyprctl output create headless "T$n" > /dev/null
    done
    # The window of the nested session itself; hidden, it would never draw and hang screenshots.
    HYPRLAND_INSTANCE_SIGNATURE="$sig" hyprctl eval 'hl.monitor({ output = "WAYLAND-1", disabled = true })' > /dev/null
    echo "$sig on $(cat "$state/display")"
    ;;
run)
    shift
    exec env HYPRLAND_INSTANCE_SIGNATURE="$(cat "$state/sig")" WAYLAND_DISPLAY="$(cat "$state/display")" \
        DBUS_SESSION_BUS_ADDRESS="$(cat "$state/bus")" "$@"
    ;;
stop)
    kill "$(cat "$state/pid")" 2>/dev/null || true
    rm -rf "$state"
    ;;
*)
    sed -n '2,6p' "$0"
    exit 1
    ;;
esac
