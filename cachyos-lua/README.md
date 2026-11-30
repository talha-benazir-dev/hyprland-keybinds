# CachyOS / Hyprland 0.55+ (Lua) port

CachyOS switched Hyprland to the **Lua config format** in 0.55. The root
`bindings.conf` in this repo uses the legacy `hyprlang` parser, which Hyprland
0.55+ no longer reads from `~/.config/hypr/hyprland.lua`-based setups.

This folder contains the same Omarchy keybindings rewritten for the Lua API and
adapted to a stock CachyOS install (Noctalia, `uwsm`, `kitty`, `nautilus`,
`firefox`, `gnome-text-editor`).

## What gets installed

| File | Destination | Purpose |
|---|---|---|
| `binds.lua` | `~/.config/hypr/config/binds.lua` | All Omarchy keybindings |
| `scripts/screenshot.sh` | `~/.config/hypr/scripts/screenshot.sh` | Region screenshot → `satty` |
| `scripts/clipboard.sh` | `~/.config/hypr/scripts/clipboard.sh` | `cliphist` + `fuzzel` picker |
| `autostart.lua` | *(reference only)* | Shows the `cliphist` watcher line the installer appends |

The installer only replaces `config/binds.lua` and adds the two scripts. Your
CachyOS animations, decorations, monitors, window/workspace rules, and existing
`autostart.lua` stay as they are. The previous `binds.lua` is copied to
`~/.config/hypr/backups/` first.

## Install

```bash
cd hyprland-keybinds/cachyos-lua
./install.sh            # bindings + scripts + reload
./install.sh --deps     # also install fuzzel, satty, cliphist, playerctl
```

Or install the optional tools yourself:

```bash
sudo pacman -S --needed fuzzel satty cliphist playerctl
```

Everything works before installing them — binds detect the tool at keypress
time and fall back to Noctalia:

| Bind | With tool | Without tool |
|---|---|---|
| `SUPER+SPACE` | `fuzzel` | Noctalia launcher |
| `SUPER+CTRL+V` | `cliphist` + `fuzzel` | Noctalia clipboard panel |
| `PRINT` | `satty` annotate | save to `~/Pictures/Screenshots` + copy |
| media keys | `playerctl` | Noctalia media control |
| `SUPER+CTRL+L` | `hyprlock` | Noctalia lock screen |
| `SUPER+SHIFT+SPACE` | `waybar` toggle | Noctalia bar toggle |

## App defaults

`binds.lua` reuses the variables from `config/variables.lua`:

```lua
TERMINAL     = "kitty"
FILE_MANAGER = "nautilus --new-window"
BROWSER      = "helium-browser"
EDITOR       = "gnome-text-editor --new-window"
```

Helium is the default browser here (`helium-browser-bin`). Firefox is still
installed; change `BROWSER` back to `firefox` if you prefer it.

### File manager

Omarchy uses GNOME Files (`nautilus`). To match it on CachyOS:

```bash
sudo pacman -S --needed nautilus
xdg-mime default org.gnome.Nautilus.desktop inode/directory
```

`SUPER+SHIFT+F` then opens Nautilus, and "Open containing folder" from
browsers/other apps uses it too.

### Media player

Omarchy has no dedicated video app: it uses **mpv** with a bundled
`mpv.desktop` that presents it as "Media Player" in pseudo-GUI mode, and points
every audio/video MIME type at it.

```bash
sudo pacman -S --needed mpv
install -Dm644 applications/mpv.desktop ~/.local/share/applications/mpv.desktop
update-desktop-database ~/.local/share/applications
```

The desktop entry's `MimeType=` list (122 types) can then be applied in one go:

```bash
grep -o '^MimeType=.*' ~/.local/share/applications/mpv.desktop |
  cut -d= -f2 | tr ';' '\n' | grep / |
  xargs -r -n1 xdg-mime default mpv.desktop
```

`Exec=mpv --player-operation-mode=pseudo-gui -- %U` gives it a window with
controls instead of the bare keyboard-driven player.

### Icons

Omarchy uses the **Yaru** icon theme in its purple accent variant
(`Yaru-purple`), which is where its lavender folder icons come from. CachyOS
ships Adwaita (blue folders), so Files looks different out of the box.

Arch/CachyOS have no Yaru package in their repos. Either `yay -S
yaru-icon-theme`, or pull the Ubuntu package and install it per-user:

```bash
curl -O http://archive.ubuntu.com/ubuntu/pool/main/y/yaru-theme/yaru-theme-icon_26.04.5.1ubuntu_all.deb
bsdtar -xf yaru-theme-icon_*.deb -C /tmp/yaru
mkdir -p /tmp/yaru/root && bsdtar -xf /tmp/yaru/data.tar.zst -C /tmp/yaru/root
cp -r /tmp/yaru/root/usr/share/icons/{Yaru,Yaru-purple} ~/.local/share/icons/
gtk-update-icon-cache -f -t ~/.local/share/icons/Yaru
gtk-update-icon-cache -f -t ~/.local/share/icons/Yaru-purple
gsettings set org.gnome.desktop.interface icon-theme 'Yaru-purple'
```

Then point the toolkits at it:

| File | Key |
|---|---|
| `~/.config/gtk-3.0/settings.ini` | `gtk-icon-theme-name=Yaru-purple` |
| `~/.config/gtk-4.0/settings.ini` | `gtk-icon-theme-name=Yaru-purple` |
| `~/.config/qt6ct/qt6ct.conf` | `icon_theme=Yaru-purple` |

`Yaru-purple` inherits `Yaru`, so both directories are needed. Other accent
variants (`Yaru-blue`, `Yaru-magenta`, `Yaru-olive`, ...) ship in the same
package; swap the name in all four places to change folder colour.

## Notes

- Notification binds map to Noctalia: `SUPER+,` opens the notification centre,
  `SUPER+SHIFT+,` clears active notifications, and `SUPER+ALT+,` toggles DND
  (Noctalia has no "dismiss last").
- `SUPER+ESC` opens the Noctalia session/power panel (lock, logout,
  lock + suspend, reboot, shutdown).
- Workspaces are global, not per-monitor. With a single monitor this is
  irrelevant. For per-monitor sets, add `workspace_rule` entries in
  `config/workspaces.lua`.
- `SUPER+M` hides a window in `special:minimized`; `SUPER+SHIFT+M` shows them.
  This replaces Omarchy's dock-based minimize.

## Cursor theme persists as white after reboot

Hyprland prefers **hyprcursor** themes and only falls back to XCursor when no
hyprcursor theme is installed. Bibata Classic ships XCursor only, while Bibata
Ice ships `manifest.hl`, so Hyprland silently loaded Ice (white) at login no
matter what `XCURSOR_THEME` said.

Fix, in `config/inputs.lua`:

```lua
cursor = {
    enable_hyprcursor = false,
}
```

`config/autostart.lua` also re-asserts the theme after startup:

```lua
hl.exec_cmd("hyprctl setcursor Bibata-Modern-Classic 24")
```

Alternatively, compile a hyprcursor variant so both codepaths agree:

```bash
hyprcursor-util -x ~/.local/share/icons/Bibata-Modern-Classic -o /tmp/hc
hyprcursor-util -c /tmp/hc/extracted_Bibata-Modern-Classic -o /tmp/hc-build
cp -r /tmp/hc-build/theme_Bibata-Modern-Classic/* ~/.local/share/icons/Bibata-Modern-Classic/
```
