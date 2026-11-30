#!/usr/bin/env bash
#
# Omarchy-style CachyOS desktop setup.
#
# Copies this repo's dotfiles into ~/.config, installs the packages, fonts,
# cursor and icon themes, wallpapers and file associations, then reloads the
# running session. Every file it replaces is backed up first.
#
# Usage:
#   ./install.sh                 full install
#   ./install.sh --skip-packages only dotfiles/themes/defaults
#   ./install.sh --help
#
# Tested on CachyOS with Hyprland 0.57 (Lua config) + uwsm.
set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
DOTFILES="$ROOT/dotfiles"
CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}"
DATA="${XDG_DATA_HOME:-$HOME/.local/share}"
STAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP="$HOME/.config-backup-$STAMP"

BIBATA_URL="https://github.com/ful1e5/Bibata_Cursor/releases/download/v2.0.7/Bibata-Modern-Classic.tar.xz"
YARU_URL="http://archive.ubuntu.com/ubuntu/pool/main/y/yaru-theme/yaru-theme-icon_26.04.5.1ubuntu_all.deb"

SKIP_PACKAGES=0

for arg in "$@"; do
    case "$arg" in
        --skip-packages) SKIP_PACKAGES=1 ;;
        -h|--help) sed -n '2,15p' "$0"; exit 0 ;;
        *) echo "unknown argument: $arg" >&2; exit 2 ;;
    esac
done

C_RESET=$'\033[0m'
C_PURPLE=$'\033[1;35m'
C_GREEN=$'\033[1;32m'
C_RED=$'\033[1;31m'

say()  { printf '\n%s==> %s%s\n' "$C_PURPLE" "$*" "$C_RESET"; }
ok()   { printf '%s  ok %s%s\n' "$C_GREEN" "$*" "$C_RESET"; }
warn() { printf '%s  !! %s%s\n' "$C_RED" "$*" "$C_RESET"; }

die() { warn "$*"; exit 1; }

SUDO=()
if (( EUID != 0 )); then
    command -v sudo >/dev/null || die "sudo not found; run as root or install sudo"
    SUDO=(sudo)
fi

TMP="$(mktemp -d)"
cleanup() { rm -rf "$TMP"; }
trap cleanup EXIT

# --- backups ---------------------------------------------------------------

backup() { # relative-path
    local rel="$1" src="$CONFIG/$1"
    if [ -e "$src" ]; then
        mkdir -p "$BACKUP/$(dirname "$rel")"
        cp -a "$src" "$BACKUP/$rel"
    fi
}

install_path() { # dotfiles-relative-path config-relative-path
    local src="$DOTFILES/$1" dest="$CONFIG/$2"
    backup "$2"
    mkdir -p "$(dirname "$dest")"
    if [ -d "$src" ]; then
        mkdir -p "$dest"
        cp -a "$src/." "$dest/"
    else
        cp -a "$src" "$dest"
    fi
}

# --- packages --------------------------------------------------------------

if (( SKIP_PACKAGES )); then
    ok "skipping package install (--skip-packages)"
else
    command -v pacman >/dev/null || die "pacman not found; this setup targets Arch/CachyOS"
    say "Installing packages"
    mapfile -t wanted < <(grep -vE '^[[:space:]]*(#|$)' "$ROOT/packages.txt")
    available=()
    for pkg in "${wanted[@]}"; do
        if pacman -Si "$pkg" >/dev/null 2>&1; then
            available+=("$pkg")
        else
            warn "package not in enabled repos, skipping: $pkg"
        fi
    done
    if ((${#available[@]})); then
        "${SUDO[@]}" pacman -S --needed --noconfirm "${available[@]}"
    fi
    ok "packages done"
fi

# --- dotfiles --------------------------------------------------------------

say "Installing dotfiles"
install_path hypr               hypr
install_path waybar             waybar
install_path fuzzel             fuzzel
install_path kitty              kitty
install_path gtk-3.0            gtk-3.0
install_path gtk-4.0            gtk-4.0
install_path qt6ct              qt6ct
install_path noctalia-config.toml noctalia/config.toml
install_path fish-config.fish   fish/config.fish
install_path uwsm-env           uwsm/env
install_path mimeapps.list      mimeapps.list
chmod +x "$CONFIG"/hypr/scripts/*.sh 2>/dev/null || true
ok "dotfiles copied (old versions in $BACKUP)"

# Media Player entry (Omarchy ships its own mpv.desktop)
mkdir -p "$DATA/applications"
cp -a "$ROOT/applications/mpv.desktop" "$DATA/applications/mpv.desktop"
update-desktop-database "$DATA/applications" >/dev/null 2>&1 || true

# --- cursor theme ----------------------------------------------------------

say "Installing Bibata Modern Classic cursor"
if [ -d "$DATA/icons/Bibata-Modern-Classic" ]; then
    ok "cursor theme already present"
else
    mkdir -p "$DATA/icons"
    curl -fsSL -o "$TMP/bibata.tar.xz" "$BIBATA_URL"
    bsdtar -xJf "$TMP/bibata.tar.xz" -C "$DATA/icons"
    ok "cursor theme installed"
fi

# --- icon theme ------------------------------------------------------------

say "Installing Yaru / Yaru-purple icons"
if [ -d "$DATA/icons/Yaru" ] && [ -d "$DATA/icons/Yaru-purple" ]; then
    ok "icon themes already present"
else
    command -v bsdtar >/dev/null || die "bsdtar is required to extract the Yaru package"
    curl -fsSL -o "$TMP/yaru.deb" "$YARU_URL"
    mkdir -p "$TMP/yaru" "$TMP/root"
    bsdtar -xf "$TMP/yaru.deb" -C "$TMP/yaru"
    bsdtar -xf "$TMP/yaru/data.tar."* -C "$TMP/root"
    mkdir -p "$DATA/icons"
    cp -a "$TMP/root/usr/share/icons/Yaru" "$DATA/icons/"
    cp -a "$TMP/root/usr/share/icons/Yaru-purple" "$DATA/icons/"
    ok "icon themes installed"
fi
gtk-update-icon-cache -f -t "$DATA/icons/Yaru" >/dev/null 2>&1 || true
gtk-update-icon-cache -f -t "$DATA/icons/Yaru-purple" >/dev/null 2>&1 || true

# --- wallpapers ------------------------------------------------------------

say "Installing wallpapers"
WALL_DIR="$HOME/Pictures/Wallpapers"
WALLPAPER="$WALL_DIR/purple-mountain-lake.png"
mkdir -p "$WALL_DIR"
cp -a "$ROOT/wallpapers/." "$WALL_DIR/"
ok "wallpapers copied to $WALL_DIR"

if pgrep -x noctalia >/dev/null 2>&1 && command -v noctalia >/dev/null 2>&1; then
    if noctalia msg wallpaper-set "$WALLPAPER" >/dev/null 2>&1; then
        ok "wallpaper applied"
    else
        warn "could not set wallpaper; run: noctalia msg wallpaper-set '$WALLPAPER'"
    fi
    if noctalia msg color-scheme-set builtin Catppuccin >/dev/null 2>&1; then
        ok "noctalia colour scheme set to Catppuccin"
    else
        warn "could not set colour scheme; run: noctalia msg color-scheme-set builtin Catppuccin"
    fi
else
    warn "noctalia not running; after login run:"
    warn "  noctalia msg wallpaper-set '$WALLPAPER'"
    warn "  noctalia msg color-scheme-set builtin Catppuccin"
fi

# --- file associations -----------------------------------------------------

say "Setting default applications"
if command -v xdg-mime >/dev/null 2>&1; then
    xdg-mime default org.gnome.Nautilus.desktop inode/directory || true
    xdg-mime default org.gnome.TextEditor.desktop text/plain || true

    if pacman -Qq helium-browser-bin >/dev/null 2>&1 || [ -f /usr/share/applications/helium.desktop ]; then
        for type in x-scheme-handler/http x-scheme-handler/https text/html application/xhtml+xml; do
            xdg-mime default helium.desktop "$type" || true
        done
        ok "Helium is the default browser"
    else
        warn "helium.desktop not found; browser defaults left unchanged"
    fi

    if [ -f "$DATA/applications/mpv.desktop" ]; then
        grep -o '^MimeType=.*' "$DATA/applications/mpv.desktop" |
            cut -d= -f2 | tr ';' '\n' | grep / |
            while read -r type; do
                xdg-mime default mpv.desktop "$type" || true
            done
        ok "mpv is the default audio/video player"
    fi
fi

# --- GTK / cursor settings -------------------------------------------------

say "Applying GTK settings"
if command -v gsettings >/dev/null 2>&1 && [ -n "${DBUS_SESSION_BUS_ADDRESS:-}" ]; then
    gsettings set org.gnome.desktop.interface gtk-theme 'adw-gtk3-dark' || true
    gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark' || true
    gsettings set org.gnome.desktop.interface icon-theme 'Yaru-purple' || true
    gsettings set org.gnome.desktop.interface cursor-theme 'Bibata-Modern-Classic' || true
    gsettings set org.gnome.desktop.interface cursor-size 24 || true
    gsettings set org.gnome.desktop.interface accent-color 'purple' || true
    gsettings set org.gnome.desktop.interface font-name 'Adwaita Sans 11' || true
    gsettings set org.gnome.desktop.interface document-font-name 'Adwaita Sans 12' || true
    gsettings set org.gnome.desktop.interface monospace-font-name 'Adwaita Mono 11' || true
    ok "gsettings applied"
else
    warn "gsettings skipped (no session bus)"
fi

if command -v systemctl >/dev/null 2>&1; then
    systemctl --user set-environment \
        BROWSER=helium-browser \
        XCURSOR_THEME=Bibata-Modern-Classic \
        HYPRCURSOR_THEME=Bibata-Modern-Classic \
        XCURSOR_SIZE=24 HYPRCURSOR_SIZE=24 >/dev/null 2>&1 || true
fi
if command -v dbus-update-activation-environment >/dev/null 2>&1; then
    dbus-update-activation-environment --systemd \
        BROWSER XCURSOR_THEME HYPRCURSOR_THEME XCURSOR_SIZE HYPRCURSOR_SIZE \
        >/dev/null 2>&1 || true
fi

# --- reload the running session -------------------------------------------

say "Reloading session"
if [ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ] && command -v hyprctl >/dev/null 2>&1; then
    hyprctl reload >/dev/null 2>&1 || true
    hyprctl setcursor Bibata-Modern-Classic 24 >/dev/null 2>&1 || true
    ok "Hyprland reloaded"
else
    warn "Hyprland not running; configuration applies at next login"
fi
pkill -USR2 -x waybar 2>/dev/null || true

say "Done"
cat <<EOF

  Backups:   $BACKUP
  Wallpaper: $WALLPAPER
  Verify:    SUPER+SHIFT+F (Nautilus), SUPER+ESC (session), SUPER+RETURN (kitty)

  Log out and back in once so uwsm picks up ~/.config/uwsm/env, the cursor
  theme and the new default browser.

EOF
