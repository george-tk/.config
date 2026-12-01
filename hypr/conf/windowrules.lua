-- Window Rules Configuration
-- See https://wiki.hypr.land/Configuring/Window-Rules/

-- nmtui: Using the new match syntax and explicit values
hl.window_rule({
    match = { title = "^(nmtui)$" },
    float = true,
    center = true,
    size = { "40%", "40%" },
})

-- Steam: Float auxiliary dialogs and subwindows
hl.window_rule({
    match = { class = "^(steam)$", title = "^(Friends List.*|Steam Settings|Screenshot Uploader.*|Music Player.*|Steam Guard.*|Steam - News.*|Steam - Self Updater.*)$" },
    float = true,
})

-- Steam Games: Prevent screen sleep / idle during gameplay and allow immediate tearing
hl.window_rule({
    match = { class = "^(steam_app_.*)$" },
    idle_inhibit = "focus",
    immediate = true,
})

-- Picture-in-Picture: Distinct Catppuccin Peach accent border (Hyprland 0.57.0+)
hl.window_rule({
    match = { title = "^(Picture-in-Picture)$" },
    float = true,
    pin = true,
    border_color = colors.peach,
})

-- Maximized windows: Accent border so hidden windows in workspace are obvious
hl.window_rule({
    match = { fullscreen_state_internal = 1 },
    border_color = colors.mauve,
})

-- Rofi: Handled by animations.conf and waybar_sync script
-- No special rules needed here currently

-- Rofi Frosted Glass Layer Rule
hl.layer_rule({
    match = { namespace = "rofi" },
    blur = true,
})

-- Wlogout Frosted Glass Layer Rule
hl.layer_rule({
    match = { namespace = "wlogout" },
    blur = true,
})

