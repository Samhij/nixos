-----------------------
---- LOOK AND FEEL ----
-----------------------

-- Refer to https://wiki.hypr.land/configuring/core/config-options/
hl.config({
    general = {
        gaps_in          = 5,
        gaps_out         = 20,

        border_size      = 2,

        col              = {
            -- Tokyo Night Blue (#7aa2f7) -> Magenta (#bb9af7)
            active_border   = { colors = { "rgba(7aa2f7ee)", "rgba(bb9af7ee)" }, angle = 45 },
            -- Tokyo Night Slate (#414868)
            inactive_border = "rgba(414868aa)",
        },

        -- Set to true to enable resizing windows by clicking and dragging on borders and gaps
        resize_on_border = false,

        -- Please see https://wiki.hypr.land/configuring/extra/tearing/ before you turn this on
        allow_tearing    = false,

        layout           = "dwindle",
    },

    decoration = {
        rounding         = 10,
        rounding_power   = 2,

        -- Change transparency of focused and unfocused windows
        active_opacity   = 0.9,
        inactive_opacity = 0.8,

        shadow           = {
            enabled      = true,
            range        = 4,
            render_power = 3,
            -- Tokyo Night Background (#1a1b26)
            color        = "0xee1a1b26",
        },

        blur             = {
            enabled  = true,
            size     = 6,
            passes   = 3,
            vibrancy = 0.2,
        },

        dim_around       = 0.28,
    },

    animations = {
        enabled = true,
    },
})

hl.curve("calm", { type = "bezier", points = { { 0.22, 1.0 }, { 0.36, 1.0 } } })

hl.animation({ leaf = "windows", enabled = true, speed = 4, bezier = "calm", style = "popin 88%" })
hl.animation({ leaf = "layers", enabled = true, speed = 3, bezier = "calm", style = "popin 88%" })
hl.animation({ leaf = "fade", enabled = true, speed = 2.5, bezier = "calm" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 3.5, bezier = "calm", style = "slidefade 15%" })

-- Hyprlauncher is a layer surface, so blur and dimming live here.
hl.layer_rule({
    match        = { namespace = "hyprlauncher" },
    blur         = true,
    ignore_alpha = 0.15,
    dim_around   = true,
})

-- Ref https://wiki.hypr.land/configuring/core/rules/workspace-rules/
-- Workspaces 1-5 stay on DP-1; 6-10 stay on DP-2.
for i = 1, 5 do
    hl.workspace_rule({
        workspace  = tostring(i),
        monitor    = "DP-1",
        default    = i == 1,
        persistent = true,
    })
end
for i = 6, 10 do
    hl.workspace_rule({
        workspace  = tostring(i),
        monitor    = "DP-2",
        default    = i == 6,
        persistent = true,
    })
end

hl.window_rule({
    match = { class = "^(discord|app.fluxer.FluxerDesktop)" },
    workspace = 10,
})

-- Hyprland warps the cursor to 0,0 when these windows follow onto workspace 10.
hl.on("window.open", function(w)
    if w == nil then
        return
    end

    local class = w.initial_class ~= "" and w.initial_class or w.class
    if class ~= "discord" and class ~= "app.fluxer.FluxerDesktop" then
        return
    end

    if w.workspace == nil or w.workspace.id ~= 10 or w.at == nil or w.size == nil then
        return
    end

    hl.dispatch(hl.dsp.cursor.move({
        x = w.at.x + w.size.x / 2,
        y = w.at.y + w.size.y / 2,
    }))
end)

-- "Smart gaps" / "No gaps when only"
-- uncomment all if you wish to use that.
-- hl.workspace_rule({ workspace = "w[tv1]", gaps_out = 0, gaps_in = 0 })
-- hl.workspace_rule({ workspace = "f[1]",   gaps_out = 0, gaps_in = 0 })
-- hl.window_rule({
--     name  = "no-gaps-wtv1",
--     match = { float = false, workspace = "w[tv1]" },
--     border_size = 0,
--     rounding    = 0,
-- })
-- hl.window_rule({
--     name  = "no-gaps-f1",
--     match = { float = false, workspace = "f[1]" },
--     border_size = 0,
--     rounding    = 0,
-- })

-- See https://wiki.hypr.land/configuring/layouts/dwindle-layout/ for more
hl.config({
    dwindle = {
        preserve_split = true, -- You probably want this
    },
})

-- See https://wiki.hypr.land/configuring/layouts/master-layout/ for more
hl.config({
    master = {
        new_status = "master",
    },
})

-- See https://wiki.hypr.land/configuring/layouts/scrolling-layout/ for more
hl.config({
    scrolling = {
        fullscreen_on_one_column = true,
    },
})
