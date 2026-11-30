#!/usr/bin/env bash
# Region screenshot -> annotate in satty (if installed), else save + copy.
# Omarchy equivalent: omarchy-capture-screenshot (omasnap).
set -euo pipefail

geometry=$(slurp) || exit 0

if command -v satty >/dev/null 2>&1; then
    grim -g "$geometry" - | satty --filename -
else
    dir="${XDG_PICTURES_DIR:-$HOME/Pictures}/Screenshots"
    mkdir -p "$dir"
    file="$dir/$(date +%Y-%m-%d_%H-%M-%S).png"
    grim -g "$geometry" "$file"
    wl-copy < "$file"
    noctalia msg notification-show "Screenshot saved" "$file" >/dev/null 2>&1 || true
fi
