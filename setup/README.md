# Full Omarchy-style CachyOS desktop

This folder captures the whole working desktop — not just keybindings — so a
fresh CachyOS + Hyprland machine can be turned into the same setup with one
command. It was exported from a real, working install on **2026-11-30**
(CachyOS, Hyprland 0.57.2 with the Lua config, single 1366×768 display).

## Quick start

```bash
git clone https://github.com/talha-benazir-dev/hyprland-keybinds.git
cd hyprland-keybinds/setup
./install.sh
```

Then **log out and back in** once (uwsm re-reads `~/.config/uwsm/env` and the
cursor theme is re-asserted at startup).

Requirements:

- CachyOS or Arch with **Hyprland 0.55+** using the Lua config and **uwsm**
  (both are CachyOS defaults).
- A graphical session for `gsettings`/`noctalia` steps; the script still
  copies everything if you run it from a TTY, it just warns.
- Network access (packages, Yaru icons, Bibata cursor).
- `sudo` (interactive password is fine).

`./install.sh --skip-packages` skips `pacman` if you want to review packages
first. Every replaced file goes to `~/.config-backup-<timestamp>/`.

## What gets installed

### Dotfiles (`dotfiles/` → `~/.config/`)

| Source | Destination | Contents |
|---|---|---|
| `hypr/` | `hypr/` | `hyprland.lua` + `config/*.lua` (binds, autostart, inputs, decorations, rules, variables), `scripts/{screenshot,clipboard}.sh`, `xdph.conf` |
| `waybar/` | `waybar/` | Catppuccin bar: workspaces, window title, clock (12 h, AM/PM), media, CPU/RAM/temp, network, volume, tray, power |
| `fuzzel/` | `fuzzel/` | Dark Catppuccin launcher |
| `noctalia-config.toml` | `noctalia/config.toml` | Noctalia with its own bar disabled (Waybar is the bar), polkit agent + panel tweaks; installer also sets its colour scheme to Catppuccin |
| `kitty/` | `kitty/` | Transparency (0.6), cursor trail, padding, Catppuccin theme |
| `fish-config.fish` | `fish/config.fish` | Sources the CachyOS fish config and silences the fastfetch greeting |
| `gtk-3.0/`, `gtk-4.0/` | same | `adw-gtk3-dark`, Yaru-purple icons, Bibata cursor |
| `qt6ct/` | `qt6ct/` | Fusion + noctalia palette + Yaru-purple icons |
| `uwsm-env` | `uwsm/env` | `BROWSER=helium-browser`, `QT_QPA_PLATFORM=wayland;xcb`, cursor vars |
| `mimeapps.list` | `mimeapps.list` | Nautilus for folders, Helium for web/HTML, mpv for all audio/video |

### Applications

| Item | Notes |
|---|---|
| `applications/mpv.desktop` | Omarchy's own "Media Player" entry (`mpv --player-operation-mode=pseudo-gui -- %U`), installed per-user |
| Waybar / fuzzel / satty / cliphist / playerctl | Omarchy's bar and picker stack, mapped to Noctalia for lock/session/notifications |
| Nautilus | File manager, same as Omarchy |
| Helium | Default browser (`helium-browser-bin`) |
| mpv | Default for every audio/video MIME type the desktop entry advertises (122 types) |

### Themes

- **Cursor:** Bibata Modern Classic (dark), downloaded from the v2.0.7 release.
  Hyprcursor is disabled in `hypr/config/inputs.lua` because Bibata ships
  XCursor only; `autostart.lua` re-asserts it with `hyprctl setcursor`.
- **Icons:** Yaru + Yaru-purple, extracted from the Ubuntu 26.04
  `yaru-theme-icon` package into `~/.local/share/icons/`. Purple folders like
  Omarchy's screenshots.
- **Wallpapers:** `wallpapers/` is copied to `~/Pictures/Wallpapers/` and the
  current one is applied with `noctalia msg wallpaper-set`.
  - `purple-mountain-lake.png` — current (Wallhaven `k82jl6`, 3840×2160)
  - `pixel-night-lake.png` — previous
  - `pixel-city-rooftop.png` — alternate

## What is machine-specific

The export came from a **single 1366×768 laptop panel (`DP-1`)**. Review these
after installing on different hardware:

| File | Setting |
|---|---|
| `hypr/config/monitors.lua` | `MODE="preferred"`, `auto` position/scale — safe, but check `hyprctl monitors` |
| `hypr/config/variables.lua` | `NUM_WPM = 3`, workspace names |
| `hypr/config/windowrules.lua` | PiP/float clamps tuned for 1366×768 |
| `noctalia/config.toml` | `accessibility.ui_scale = 1.20` |
| `waybar/style.css` | 13 px font, compact modules for the small screen |

## Manual install (no script)

Run these from `setup/`; back up `~/.config` first.

```bash
# 1. packages
sudo pacman -S --needed $(grep -vE '^\s*(#|$)' packages.txt)

# 2. dotfiles
cp -a ~/.config/hypr ~/.config-backup-hypr
cp -a dotfiles/hypr/. ~/.config/hypr/
# ...repeat for waybar, fuzzel, kitty, gtk-3.0, gtk-4.0, qt6ct
install -Dm644 dotfiles/noctalia-config.toml ~/.config/noctalia/config.toml
install -Dm644 dotfiles/fish-config.fish    ~/.config/fish/config.fish
install -Dm644 dotfiles/uwsm-env            ~/.config/uwsm/env
install -Dm644 dotfiles/mimeapps.list       ~/.config/mimeapps.list
install -Dm644 applications/mpv.desktop     ~/.local/share/applications/mpv.desktop

# 3. themes
# Bibata (cursor)
curl -fsSL -o /tmp/bibata.tar.xz https://github.com/ful1e5/Bibata_Cursor/releases/download/v2.0.7/Bibata-Modern-Classic.tar.xz
bsdtar -xJf /tmp/bibata.tar.xz -C ~/.local/share/icons
# Yaru (icons)
curl -fsSL -o /tmp/yaru.deb http://archive.ubuntu.com/ubuntu/pool/main/y/yaru-theme/yaru-theme-icon_26.04.5.1ubuntu_all.deb
bsdtar -xf /tmp/yaru.deb -C /tmp/yaru-pkg && mkdir -p /tmp/yaru-root
bsdtar -xf /tmp/yaru-pkg/data.tar.zst -C /tmp/yaru-root
cp -r /tmp/yaru-root/usr/share/icons/{Yaru,Yaru-purple} ~/.local/share/icons/
gtk-update-icon-cache -f -t ~/.local/share/icons/Yaru
gtk-update-icon-cache -f -t ~/.local/share/icons/Yaru-purple

# 4. wallpaper
mkdir -p ~/Pictures/Wallpapers
cp wallpapers/*.png ~/Pictures/Wallpapers/
noctalia msg wallpaper-set ~/Pictures/Wallpapers/purple-mountain-lake.png

# 5. defaults
xdg-mime default org.gnome.Nautilus.desktop inode/directory
for t in x-scheme-handler/http x-scheme-handler/https text/html application/xhtml+xml; do
  xdg-mime default helium.desktop "$t"
done
grep -o '^MimeType=.*' ~/.local/share/applications/mpv.desktop |
  cut -d= -f2 | tr ';' '\n' | grep / | xargs -r -n1 xdg-mime default mpv.desktop
gsettings set org.gnome.desktop.interface icon-theme 'Yaru-purple'
gsettings set org.gnome.desktop.interface cursor-theme 'Bibata-Modern-Classic'
hyprctl reload && hyprctl setcursor Bibata-Modern-Classic 24
```

## Verification checklist

| Check | Expected |
|---|---|
| `hyprctl getoption cursor:enable_hyprcursor` | `false` |
| `hyprctl -j binds \| jq '[.[] \| select(.key=="Escape")] \| length'` | `1` (SUPER+ESC power menu) |
| `pgrep -x waybar` / `pgrep -x noctalia` | both running, one bar visible |
| `xdg-mime query default inode/directory` | `org.gnome.Nautilus.desktop` |
| `xdg-mime query default x-scheme-handler/https` | `helium.desktop` |
| `xdg-mime query default video/mp4` | `mpv.desktop` |
| `gsettings get org.gnome.desktop.interface icon-theme` | `'Yaru-purple'` |
| `noctalia msg wallpaper-get` | `…/purple-mountain-lake.png` |
| `noctalia msg color-scheme-get` | `builtin Catppuccin` |
| Open Nautilus | lavender folders, dark header bar |
| New kitty tab | no fastfetch greeting |

## Rollback

```bash
# stop the session, then
rm -rf ~/.config/hypr ~/.config/waybar ...        # touched dirs
cp -a ~/.config-backup-<timestamp>/. ~/.config/
```

Or restore just one file from the backup directory printed by the installer.

## Credits / licences

- Keybinding port and scripts: this repo.
- [Yaru](https://github.com/ubuntu/yaru) icon theme — GPL-3.0, packaged by Ubuntu.
- [Bibata Cursor](https://github.com/ful1e5/Bibata_Cursor) — GPL-3.0.
- [Omarchy](https://github.com/basecamp/omarchy) — MIT, for the bind layout,
  `mpv.desktop`, and the overall visual direction.
- Wallpapers: Wallhaven (`k82jl6` by Alriyami), plus the earlier pixel pieces.
