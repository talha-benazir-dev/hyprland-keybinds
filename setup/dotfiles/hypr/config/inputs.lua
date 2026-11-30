-- Input configuration

hl.config({
    input = {
        -- sensitivity = -0.25,
        accel_profile = "flat",
    },
    -- Bibata Classic is XCursor-only. Keep hyprcursor off so Hyprland uses
    -- XCURSOR_THEME instead of falling back to the installed hyprcursor theme.
    cursor = {
        enable_hyprcursor = false,
        -- no_hardware_cursors = 1, -- uncomment if the cursor disappears or glitches
    },
})

hl.gesture({ fingers = 4, direction = "horizontal", action = "workspace" })
hl.gesture({ fingers = 3, direction = "down",       action = "close" })
hl.gesture({ fingers = 3, direction = "up",         action = "fullscreen" })
hl.gesture({ fingers = 3, direction = "left",       action = "float" })
