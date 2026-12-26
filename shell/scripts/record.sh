#!/usr/bin/env bash
# Starts recording the focused screen with its sound, or stops the recording that runs.
set -uo pipefail

pidfile="${XDG_RUNTIME_DIR:-/tmp}/satin-record.pid"

if [ -f "$pidfile" ] && kill -INT "$(cat "$pidfile")" 2>/dev/null; then
    rm -f "$pidfile"
    exit 0
fi

dir="$(xdg-user-dir VIDEOS 2>/dev/null || echo "$HOME/Videos")/Recordings"
mkdir -p "$dir"
file="$dir/$(date +%F_%H-%M-%S).mp4"

gpu-screen-recorder -w "$(hyprctl monitors -j | jq -r '.[] | select(.focused) | .name')" -f 60 -a default_output -o "$file" &
echo $! > "$pidfile"
notify-send -a Satin -e "Recording" "The same keys stop it"
wait $!
rm -f "$pidfile"
if [ -s "$file" ]; then
    notify-send -a Satin "Recording saved" "$file"
else
    notify-send -a Satin "Recording failed" "gpu-screen-recorder could not start"
fi
