#!/usr/bin/env bash
# screenshot.sh area|screen: saves a picture, copies it and hands it to the pill.
set -uo pipefail

dir="$(xdg-user-dir PICTURES 2>/dev/null || echo "$HOME/Pictures")/Screenshots"
mkdir -p "$dir"
file="$dir/$(date +%F_%H-%M-%S).png"

case "${1:-area}" in
area)
    # Esc gives nothing, a mere click an empty area.
    geometry="$(slurp 2>/dev/null)" || exit 0
    [[ $geometry =~ \ [1-9][0-9]*x[1-9][0-9]*$ ]] || exit 0
    grim -g "$geometry" "$file" || exit 1
    ;;
screen)
    grim -o "$(hyprctl monitors -j | jq -r '.[] | select(.focused) | .name')" "$file" || exit 1
    ;;
*) echo "usage: screenshot.sh area|screen" >&2; exit 2 ;;
esac

wl-copy -t image/png < "$file"
qs -p "$(cd "$(dirname "$0")/.." && pwd)" ipc call satin shot "$file"
