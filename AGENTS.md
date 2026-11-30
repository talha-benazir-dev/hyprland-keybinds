# AGENTS.md — applying this setup

This repo holds a complete, working **CachyOS + Hyprland (Lua config) + uwsm**
desktop styled after Omarchy. `setup/` is self-contained: dotfiles, wallpapers,
themes and an idempotent installer. `cachyos-lua/` is the older keybind-only
port and is superseded by `setup/dotfiles/hypr/config/binds.lua`.

## Task

When asked to "implement this setup here":

1. Confirm the target is Arch-based (`pacman`), runs Hyprland **0.55+ with Lua
   config**, and uses **uwsm**. If it is not, stop and explain the mismatch —
   do not force these files onto a non-Lua Hyprland.
2. Run:

   ```bash
   cd setup
   ./install.sh            # or --skip-packages after reviewing packages.txt
   ```

   The script needs `sudo` (it may prompt) and network access.
3. **Log out and back in** — uwsm only re-reads `~/.config/uwsm/env` at session
   start, and the cursor theme is re-asserted by `hypr/config/autostart.lua`.
4. Verify with the checklist below before reporting success.

## Verification (must all pass)

```bash
hyprctl getoption cursor:enable_hyprcursor          # false
hyprctl -j binds | jq '[.[]|select(.key=="Escape")]|length'   # 1
pgrep -x waybar && pgrep -x noctalia               # both running
xdg-mime query default inode/directory             # org.gnome.Nautilus.desktop
xdg-mime query default x-scheme-handler/https      # helium.desktop
xdg-mime query default video/mp4                   # mpv.desktop
gsettings get org.gnome.desktop.interface icon-theme        # 'Yaru-purple'
noctalia msg wallpaper-get                         # .../purple-mountain-lake.png
noctalia msg color-scheme-get                      # builtin Catppuccin
```

Visual: exactly one bar (Waybar), purple folder icons in Nautilus, dark Bibata
cursor, no fastfetch greeting in a new kitty tab.

## Guardrails

- **Back up before overwriting.** `install.sh` copies every replaced file to
  `~/.config-backup-<timestamp>/`; preserve that behaviour if you edit it.
- Never touch `~/.ssh`, browser profiles, credentials or `~/.local/state`
  beyond what the installer does.
- Keep machine-specific assumptions visible: the export is from a single
  1366×768 `DP-1` panel. Check `hypr/config/monitors.lua`,
  `waybar/style.css`, `noctalia/config.toml` (`ui_scale = 1.20`) and adjust
  for a different display instead of blindly copying.
- Do not re-enable hyprcursor. Bibata Modern Classic is XCursor-only; that is
  what makes the dark cursor stick across reboots.
- If `helium-browser-bin` is unavailable (plain Arch), fall back to Firefox
  and update `dotfiles/uwsm-env` + `dotfiles/mimeapps.list` accordingly.
- Wallpaper application requires a running Noctalia session; from a TTY, leave
  the command for the user to run after login.

## Layout

| Path | Purpose |
|---|---|
| `setup/install.sh` | full installer (packages, dotfiles, themes, defaults, reload) |
| `setup/dotfiles/` | everything copied into `~/.config` |
| `setup/wallpapers/` | current + alternate wallpapers |
| `setup/applications/mpv.desktop` | Omarchy's Media Player entry |
| `setup/packages.txt` | Arch packages the setup needs |
| `setup/README.md` | human-readable details, manual steps, rollback |
| `cachyos-lua/` | legacy keybind-only port (kept for reference) |

## Common failures

| Symptom | Cause / fix |
|---|---|
| No bar | Waybar not installed/running; `pkill -USR2 -x waybar` or re-login |
| Two bars | Noctalia's bar re-enabled; `bar.default.enabled = false` in `~/.config/noctalia/config.toml` |
| White cursor | Hyprcursor re-enabled, or `XCURSOR_THEME` unset; see setup/README → Themes |
| Blue folders | Icon theme reset to Adwaita; `gsettings set … icon-theme 'Yaru-purple'` |
| Videos open in Kdenlive/Firefox | Re-run the mpv MIME loop from `setup/README.md` |
| Wallpaper missing | `noctalia msg wallpaper-set ~/Pictures/Wallpapers/purple-mountain-lake.png` |
