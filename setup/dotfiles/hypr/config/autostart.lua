-- Auto-start config
-- if you dont use UWSM add your auto start programs here, otherwise use XDG autostart https://wiki.archlinux.org/title/XDG_Autostart

hl.on("hyprland.start", function ()
    hl.exec_cmd("dbus-update-activation-environment --systemd --all")
    -- Waybar first so it owns org.kde.StatusNotifierWatcher (tray icons);
    -- noctalia then uses it as an external watcher for notifications/lock.
    hl.exec_cmd("waybar")
    hl.exec_cmd("noctalia")
    hl.exec_cmd("xhost +SI:localuser:root")
    -- Re-assert the XCursor theme (Bibata Classic ships no hyprcursor manifest)
    hl.exec_cmd("hyprctl setcursor Bibata-Modern-Classic 24")
    -- Clipboard history for SUPER+CTRL+V (no-op until cliphist is installed)
    hl.exec_cmd("command -v cliphist >/dev/null 2>&1 && wl-paste --watch cliphist store")
end)
