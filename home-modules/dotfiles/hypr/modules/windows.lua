--------------------------------
---- WINDOWS AND WORKSPACES ----
--------------------------------

-- See https://wiki.hypr.land/configuring/core/rules/

local suppressMaximizeRule = hl.window_rule({
    -- Ignore maximize requests from all apps. You'll probably like this.
    name           = "suppress-maximize-events",
    match          = { class = ".*" },

    suppress_event = "maximize",
})
-- suppressMaximizeRule:set_enabled(false)

hl.window_rule({
    -- Fix some dragging issues with XWayland
    name     = "fix-xwayland-drags",
    match    = {
        class      = "^$",
        title      = "^$",
        xwayland   = true,
        float      = true,
        fullscreen = false,
        pin        = false,
    },

    no_focus = true,
})

-- Hyprland-run windowrule
hl.window_rule({
    name  = "move-hyprland-run",
    match = { class = "hyprland-run" },

    move  = "20 monitor_h-120",
    float = true,
})

hl.window_rule({
    name = "no-transparent",
    match = { class = "^(firefox|code)" },
    opacity = "1.0 override"
})

hl.window_rule({
    match = { class = "org.pulseaudio.pavucontrol" },
    workspace = 9,
})

hl.window_rule({
    name = "peripheral-battery-popup",
    match = { class = "^(io.sam.PeripheralBattery|peripheral-battery)$" },
    float = true,
    pin = true,
    size = "320 250",
    move = "monitor_w-348 52",
    opacity = "1.0 override",
})
