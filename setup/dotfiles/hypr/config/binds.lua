-- =============================================================================
--  Omarchy keybindings, ported to CachyOS Hyprland 0.57 (Lua config)
-- =============================================================================
--
--  Source:  https://github.com/talha-benazir-dev/hyprland-keybinds
--           (bindings.conf, written for Omarchy 4.0 / hyprlang)
--
--  This file replaces CachyOS's default binds.lua. The rest of the CachyOS
--  config (animations, decorations, monitors, rules, noctalia) is untouched.
--  Original file backed up in ~/.config/hypr/backups/.
--
--  App defaults use what is actually installed on this machine:
--    terminal = kitty, file manager = nautilus, browser = helium,
--    editor = gnome-text-editor, launcher = fuzzel (falls back to noctalia),
--    bar = noctalia (falls back to waybar if installed).
--
--  Optional tools (fuzzel, satty, cliphist, playerctl, hyprlock) are detected
--  at keypress time, so binds keep working before/after you install them.
-- =============================================================================

local mainMod = "SUPER"

-- UWSM is in use on CachyOS; launch GUI apps through it.
local launchPrefix = "uwsm app -- "

-- Dynamic helpers: use the repo's tool if present, otherwise noctalia.
local function have(bin)
    return "command -v " .. bin .. " >/dev/null 2>&1"
end

-- Using `if` (not `&& ... || ...`) so cancelling a picker does not trigger
-- the fallback action.
local launcher = "if " .. have("fuzzel") .. "; then fuzzel; else noctalia msg panel-toggle launcher; fi"
local barToggle = "if pgrep -x waybar >/dev/null 2>&1; then pkill -USR1 waybar; else noctalia msg bar-toggle; fi"
local clipboard = "if " .. have("cliphist") .. " && " .. have("fuzzel") .. "; then $HOME/.config/hypr/scripts/clipboard.sh; else noctalia msg panel-toggle clipboard; fi"
local screenshot = "if " .. have("satty") .. "; then $HOME/.config/hypr/scripts/screenshot.sh; else noctalia msg screenshot-region; fi"
local lock = "if " .. have("hyprlock") .. "; then hyprlock; else noctalia msg session lock; fi"

-- Media keys: playerctl if installed, otherwise noctalia's MPRIS control.
local function media(action, noctaliaAction)
    return "if " .. have("playerctl") .. "; then playerctl " .. action .. "; else noctalia msg media " .. noctaliaAction .. "; fi"
end

-- =============================================================================
--  WINDOW MANAGEMENT
-- =============================================================================

-- Close (Omarchy bound both Q and W)
hl.bind(mainMod .. " + Q", hl.dsp.window.close())
hl.bind(mainMod .. " + W", hl.dsp.window.close())

hl.bind(mainMod .. " + T", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen())
hl.bind(mainMod .. " + ALT + F", hl.dsp.window.fullscreen({ mode = "maximized" }))
hl.bind(mainMod .. " + P", hl.dsp.window.pseudo())
hl.bind(mainMod .. " + J", hl.dsp.layout("togglesplit"))
hl.bind(mainMod .. " + O", hl.dsp.window.pin())

-- Focus
hl.bind(mainMod .. " + Left",  hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + Right", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + Up",    hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + Down",  hl.dsp.focus({ direction = "down" }))

-- Swap windows
hl.bind(mainMod .. " + SHIFT + Left",  hl.dsp.window.swap({ direction = "l" }))
hl.bind(mainMod .. " + SHIFT + Right", hl.dsp.window.swap({ direction = "r" }))
hl.bind(mainMod .. " + SHIFT + Up",    hl.dsp.window.swap({ direction = "u" }))
hl.bind(mainMod .. " + SHIFT + Down",  hl.dsp.window.swap({ direction = "d" }))

-- Window groups (native Hyprland groups)
hl.bind(mainMod .. " + G", hl.dsp.group.toggle())
hl.bind(mainMod .. " + ALT + G", hl.dsp.window.move({ out_of_group = true }))
hl.bind(mainMod .. " + ALT + Left",  hl.dsp.window.move({ into_group = "l" }))
hl.bind(mainMod .. " + ALT + Right", hl.dsp.window.move({ into_group = "r" }))
hl.bind(mainMod .. " + ALT + Up",    hl.dsp.window.move({ into_group = "u" }))
hl.bind(mainMod .. " + ALT + Down",  hl.dsp.window.move({ into_group = "d" }))
hl.bind(mainMod .. " + ALT + Tab",       hl.dsp.group.next())
hl.bind(mainMod .. " + ALT + SHIFT + Tab", hl.dsp.group.prev())

-- Alt-Tab cycling: cycle, then raise (two actions on one chord)
hl.bind("ALT + Tab", function()
    hl.dispatch(hl.dsp.window.cycle_next())
    hl.dispatch(hl.dsp.window.bring_to_top())
end)
hl.bind("ALT + SHIFT + Tab", function()
    hl.dispatch(hl.dsp.window.cycle_next({ next = false }))
    hl.dispatch(hl.dsp.window.bring_to_top())
end)

-- Monitors
hl.bind("CONTROL + ALT + Tab",       hl.dsp.focus({ monitor = "+1" }))
hl.bind("CONTROL + ALT + SHIFT + Tab", hl.dsp.focus({ monitor = "-1" }))
hl.bind(mainMod .. " + SHIFT + ALT + Left",  hl.dsp.workspace.move({ monitor = "l" }))
hl.bind(mainMod .. " + SHIFT + ALT + Right", hl.dsp.workspace.move({ monitor = "r" }))
hl.bind(mainMod .. " + SHIFT + ALT + Up",    hl.dsp.workspace.move({ monitor = "u" }))
hl.bind(mainMod .. " + SHIFT + ALT + Down",  hl.dsp.workspace.move({ monitor = "d" }))
hl.bind(mainMod .. " + SHIFT + CONTROL + Left",  hl.dsp.window.move({ monitor = "l" }))
hl.bind(mainMod .. " + SHIFT + CONTROL + Right", hl.dsp.window.move({ monitor = "r" }))
hl.bind(mainMod .. " + SHIFT + CONTROL + Up",    hl.dsp.window.move({ monitor = "u" }))
hl.bind(mainMod .. " + SHIFT + CONTROL + Down",  hl.dsp.window.move({ monitor = "d" }))

-- Keyboard resize (minus / equal, three step sizes)
hl.bind(mainMod .. " + Minus",       hl.dsp.window.resize({ x = -100, y = 0, relative = true }))
hl.bind(mainMod .. " + Equal",       hl.dsp.window.resize({ x =  100, y = 0, relative = true }))
hl.bind(mainMod .. " + SHIFT + Minus", hl.dsp.window.resize({ x = 0, y = -100, relative = true }))
hl.bind(mainMod .. " + SHIFT + Equal", hl.dsp.window.resize({ x = 0, y =  100, relative = true }))
hl.bind(mainMod .. " + ALT + Minus",       hl.dsp.window.resize({ x = -25, y = 0, relative = true }))
hl.bind(mainMod .. " + ALT + Equal",       hl.dsp.window.resize({ x =  25, y = 0, relative = true }))
hl.bind(mainMod .. " + SHIFT + ALT + Minus", hl.dsp.window.resize({ x = 0, y = -25, relative = true }))
hl.bind(mainMod .. " + SHIFT + ALT + Equal", hl.dsp.window.resize({ x = 0, y =  25, relative = true }))
hl.bind(mainMod .. " + CONTROL + Minus",       hl.dsp.window.resize({ x = -300, y = 0, relative = true }))
hl.bind(mainMod .. " + CONTROL + Equal",       hl.dsp.window.resize({ x =  300, y = 0, relative = true }))
hl.bind(mainMod .. " + SHIFT + CONTROL + Minus", hl.dsp.window.resize({ x = 0, y = -300, relative = true }))
hl.bind(mainMod .. " + SHIFT + CONTROL + Equal", hl.dsp.window.resize({ x = 0, y =  300, relative = true }))

-- Mouse move / resize
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag())
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize())

-- Scratchpad
hl.bind(mainMod .. " + S", hl.dsp.workspace.toggle_special("scratchpad"))
hl.bind(mainMod .. " + ALT + S", hl.dsp.window.move({ workspace = "special:scratchpad", follow = false }))

-- Quake-style console workspace
hl.bind(mainMod .. " + grave", hl.dsp.workspace.toggle_special("qconsole"))
hl.bind(mainMod .. " + SHIFT + grave", hl.dsp.window.move({ workspace = "special:qconsole", follow = false }))

-- "Minimize" (hide in a special workspace; Hyprland has no native minimize)
hl.bind(mainMod .. " + M", hl.dsp.window.move({ workspace = "special:minimized", follow = false }))
hl.bind(mainMod .. " + SHIFT + M", hl.dsp.workspace.toggle_special("minimized"))

-- =============================================================================
--  WORKSPACES
-- =============================================================================

local keys = { "1", "2", "3", "4", "5", "6", "7", "8", "9", "0" }
for i, key in ipairs(keys) do
    hl.bind(mainMod .. " + " .. key,                       hl.dsp.focus({ workspace = i }))
    hl.bind(mainMod .. " + SHIFT + " .. key,               hl.dsp.window.move({ workspace = i }))
    hl.bind(mainMod .. " + SHIFT + ALT + " .. key,         hl.dsp.window.move({ workspace = i, follow = false }))
end

hl.bind(mainMod .. " + Tab",         hl.dsp.focus({ workspace = "m+1" }))
hl.bind(mainMod .. " + SHIFT + Tab", hl.dsp.focus({ workspace = "m-1" }))
hl.bind(mainMod .. " + CONTROL + Tab", hl.dsp.focus({ workspace = "previous" }))

-- Scroll to change workspace
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "m+1" }))
hl.bind(mainMod .. " + mouse_up",   hl.dsp.focus({ workspace = "m-1" }))

-- =============================================================================
--  APPLICATIONS
-- =============================================================================

hl.bind(mainMod .. " + Return",            hl.dsp.exec_cmd(launchPrefix .. TERMINAL))
hl.bind(mainMod .. " + SHIFT + Return",    hl.dsp.exec_cmd(launchPrefix .. BROWSER))
hl.bind(mainMod .. " + SHIFT + B",         hl.dsp.exec_cmd(launchPrefix .. BROWSER))
hl.bind(mainMod .. " + SHIFT + ALT + B",   hl.dsp.exec_cmd(launchPrefix .. BROWSER .. " --private-window"))
hl.bind(mainMod .. " + SHIFT + F",         hl.dsp.exec_cmd(launchPrefix .. FILE_MANAGER))
hl.bind(mainMod .. " + SHIFT + ALT + F",   hl.dsp.exec_cmd(launchPrefix .. FILE_MANAGER))
hl.bind(mainMod .. " + SHIFT + N",         hl.dsp.exec_cmd(launchPrefix .. EDITOR))

-- Launcher (fuzzel if installed, otherwise noctalia's launcher)
hl.bind(mainMod .. " + Space",     hl.dsp.exec_cmd(launcher))
hl.bind(mainMod .. " + ALT + Space", hl.dsp.exec_cmd(launcher))

-- Bar visibility (waybar if running, otherwise noctalia)
hl.bind(mainMod .. " + SHIFT + Space", hl.dsp.exec_cmd(barToggle))

-- =============================================================================
--  MEDIA / SYSTEM
-- =============================================================================

-- Volume (PipeWire / wireplumber), capped at 100%
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),        { locked = true, repeating = true })
hl.bind("ALT + XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 1%+"), { locked = true, repeating = true })
hl.bind("ALT + XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 1%-"),        { locked = true, repeating = true })
hl.bind("XF86AudioMute",    hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),   { locked = true })
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), { locked = true })

-- Brightness
hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd("brightnessctl set 5%+"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl set 5%-"), { locked = true, repeating = true })
hl.bind("ALT + XF86MonBrightnessUp",   hl.dsp.exec_cmd("brightnessctl set 1%+"), { locked = true, repeating = true })
hl.bind("ALT + XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl set 1%-"), { locked = true, repeating = true })
hl.bind("SHIFT + XF86MonBrightnessUp",   hl.dsp.exec_cmd("brightnessctl set 100%"), { locked = true })
hl.bind("SHIFT + XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl set 1%"),   { locked = true })

-- Media transport (playerctl if installed, otherwise noctalia)
hl.bind("XF86AudioPlay",  hl.dsp.exec_cmd(media("play-pause", "toggle")), { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd(media("play-pause", "toggle")), { locked = true })
hl.bind("XF86AudioNext",  hl.dsp.exec_cmd(media("next", "next")),         { locked = true })
hl.bind("XF86AudioPrev",  hl.dsp.exec_cmd(media("previous", "previous")), { locked = true })
hl.bind("XF86Eject",      hl.dsp.exec_cmd("eject"),                       { locked = true })

-- Screenshots: region -> satty if installed, otherwise noctalia
hl.bind("Print",                 hl.dsp.exec_cmd(screenshot))
hl.bind(mainMod .. " + CONTROL + ALT + C", hl.dsp.exec_cmd(screenshot))

-- Color picker (copies hex)
hl.bind(mainMod .. " + Print", hl.dsp.exec_cmd("hyprpicker -a"))

-- Clipboard history (cliphist + fuzzel if installed, otherwise noctalia)
hl.bind(mainMod .. " + CONTROL + V", hl.dsp.exec_cmd(clipboard))

-- Lock (hyprlock if installed, otherwise noctalia's lock screen)
hl.bind(mainMod .. " + CONTROL + L", hl.dsp.exec_cmd(lock))
hl.bind("XF86PowerOff", hl.dsp.exec_cmd(lock), { locked = true })

-- Power menu (noctalia session panel: lock / logout / suspend / reboot / shutdown)
hl.bind(mainMod .. " + Escape", hl.dsp.exec_cmd("noctalia msg panel-toggle session"))

-- Notifications (noctalia owns notifications on CachyOS)
hl.bind(mainMod .. " + comma",         hl.dsp.exec_cmd("noctalia msg panel-toggle control-center notifications"))
hl.bind(mainMod .. " + SHIFT + comma", hl.dsp.exec_cmd("noctalia msg notification-clear-active"))
hl.bind(mainMod .. " + ALT + comma",   hl.dsp.exec_cmd("noctalia msg notification-dnd-toggle"))

-- =============================================================================
--  NOT PORTED (Omarchy / Quickshell-only)
-- =============================================================================
--  SUPER+CTRL+{A,B,D,N,P,...}              quickshell hardware panels
--  SUPER+CTRL+{1..9}                       bar panel shortcuts
--  SUPER+SHIFT+{A,C,E,...}                 web apps / email
--  SUPER+CTRL+{R,ALT+R,SHIFT+CTRL+R}       reminders
--  SUPER+CTRL+ALT+{T,B,W}                  time / battery / weather toasts
--  SUPER+L / SUPER+ALT+L                   workspace-layout cycle
--  SUPER+SLASH / SUPER+ALT+SLASH           monitor scaling helper
--  SUPER+CTRL+DELETE                       laptop display toggle
--  SUPER+BACKSPACE / SHIFT+BACKSPACE       transparency / gaps toggles
--  SUPER+I / SUPER+SHIFT+I                 input-method (fcitx5) switching
--  ALT+SPACE / ALT+Alt_R                   dictation
--  SUPER+CTRL+{Z,ALT+Z}                    cursor zoom
--  SUPER+CTRL+S / SUPER+CTRL+PERIOD        share / transcode
--  SUPER+CTRL+{Print,C}                    OCR screenshot
--  ALT+PRINT                               screen recording (wf-recorder)
-- =============================================================================
