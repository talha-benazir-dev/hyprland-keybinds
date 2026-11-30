#!/usr/bin/env bash
# Install the Omarchy keybindings into a CachyOS Hyprland 0.55+ Lua config.
#
#   ./install.sh          install binds + scripts, reload Hyprland
#   ./install.sh --deps   also install the optional tools (needs sudo)
#
# Safe to re-run: existing binds.lua/autostart.lua are timestamped in
# ~/.config/hypr/backups/ before being touched.
set -euo pipefail

here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
hypr="${XDG_CONFIG_HOME:-$HOME/.config}/hypr"
stamp=$(date +%Y%m%d-%H%M%S)

if [ ! -f "$hypr/hyprland.lua" ]; then
    echo "error: $hypr/hyprland.lua not found." >&2
    echo "This installer targets the Hyprland 0.55+ Lua config." >&2
    echo "For the legacy hyprlang setup, use ../bindings.conf and ../hyprland.conf." >&2
    exit 1
fi

mkdir -p "$hypr/backups" "$hypr/config" "$hypr/scripts"

if [ -f "$hypr/config/binds.lua" ]; then
    cp -a "$hypr/config/binds.lua" "$hypr/backups/binds.lua.$stamp"
fi

cp "$here/binds.lua" "$hypr/config/binds.lua"
cp "$here/scripts/"*.sh "$hypr/scripts/"
chmod +x "$hypr/scripts/"*.sh

# Keep clipboard history alive for SUPER+CTRL+V. Appended as its own handler so
# the user's existing autostart.lua is never rewritten.
if [ -f "$hypr/config/autostart.lua" ] && ! grep -q "cliphist store" "$hypr/config/autostart.lua"; then
    cp -a "$hypr/config/autostart.lua" "$hypr/backups/autostart.lua.$stamp"
    cat >> "$hypr/config/autostart.lua" <<'EOF'

-- Clipboard history for SUPER+CTRL+V (no-op until cliphist is installed)
hl.on("hyprland.start", function ()
    hl.exec_cmd("command -v cliphist >/dev/null 2>&1 && wl-paste --watch cliphist store")
end)
EOF
fi

if [ "${1:-}" = "--deps" ]; then
    sudo pacman -S --needed fuzzel satty cliphist playerctl
fi

if command -v hyprctl >/dev/null 2>&1; then
    hyprctl reload >/dev/null 2>&1 || true
fi

echo "Installed keybindings -> $hypr/config/binds.lua"
echo "Installed scripts     -> $hypr/scripts/"
echo "Backups               -> $hypr/backups/"
echo
echo "Optional tools improve the experience:"
echo "  sudo pacman -S --needed fuzzel satty cliphist playerctl"
echo "Until then, those binds fall back to noctalia."
