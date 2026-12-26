------------------
---- MONITORS ----
------------------

-- See https://wiki.hypr.land/configuring/core/monitors/
hl.monitor({
    output   = "DP-1",
    mode     = "2560x1440@240",
    position = "0x0",
    scale    = "auto",
})

hl.monitor({
    output   = "DP-2",
    mode     = "2560x1440@155",
    position = "2560x0",
    scale    = "auto",
})


---------------------
---- MY PROGRAMS ----
---------------------

-- Set programs that you use
local terminal    = "kitty"
local fileManager = "nemo"
local menu        = "hyprlauncher"
local browser     = "firefox"
local lock        = "hyprlock"


-------------------
---- AUTOSTART ----
-------------------

-- See https://wiki.hypr.land/configuring/core/autostart/
-- Discord, Fluxer, OpenRGB, and Steam create tray icons during startup. Wait
-- until Waybar owns the StatusNotifier host so those icons are not dropped.
local waitForTray = (os.getenv("HOME") or "/home/sam") .. "/.config/hypr/wait-for-tray.sh"

hl.on("hyprland.start", function()
    hl.exec_cmd(menu .. " -d")
    hl.exec_cmd("hyprpaper")
    hl.exec_cmd("pavucontrol")
    hl.exec_cmd(waitForTray .. " discord")
    -- Fluxer hides to the tray on --autostart when Start Minimized is enabled.
    hl.exec_cmd(waitForTray .. " fluxer-bin --autostart")
    -- OpenRGB hides to the tray with --startminimized.
    hl.exec_cmd(waitForTray .. " openrgb --startminimized")
    -- Steam hides to the tray with -silent.
    hl.exec_cmd(waitForTray .. " steam -silent")
end)

-------------------------------
---- ENVIRONMENT VARIABLES ----
-------------------------------

-- See https://wiki.hypr.land/configuring/core/environment-variables/

hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("HYPRSHOT_DIR", "/home/sam/Pictures/Screenshots")

-----------------------
----- PERMISSIONS -----
-----------------------

-- See https://wiki.hypr.land/configuring/core/advanced-configuration/permissions/
-- Please note permission changes here require a Hyprland restart and are not applied on-the-fly
-- for security reasons


----------------
----  MISC  ----
----------------

hl.config({
    misc = {
        force_default_wallpaper = -1,    -- Set to 0 or 1 to disable the anime mascot wallpapers
        disable_hyprland_logo   = false, -- If true disables the random hyprland logo / anime girl background. :(
        vrr                     = 0,
        middle_click_paste      = false,
    },
})

-- DP-1 is HDR-capable. Hyprland 0.57 auto-HDR modesets the panel on fullscreen,
-- which blanks the monitor and leaves SDR colors looking wrong.
hl.config({
    render = {
        cm_auto_hdr = 0,
    },
})


----------------
---- LAYERS ----
----------------

hl.config({
    layers = {
        allow_new_top_layers_over_existing_fullscreen = true, -- Set to false to make newly mapped top layers render below existing covering fullscreen window
    },
})


---------------
---- INPUT ----
---------------

hl.config({
    input = {
        kb_layout     = "us",
        kb_variant    = "",
        kb_model      = "",
        kb_options    = "",
        kb_rules      = "",

        follow_mouse  = 1,

        sensitivity   = -0.6, -- -1.0 - 1.0, 0 means no modification.
        accel_profile = "flat",

        touchpad      = {
            natural_scroll = false,
        },
    },
})

hl.gesture({
    fingers = 3,
    direction = "horizontal",
    action = "workspace"
})

-- Example per-device config
-- See https://wiki.hypr.land/configuring/core/devices/ for more
hl.device({
    name        = "epic-mouse-v1",
    sensitivity = -0.5,
})

return {
    terminal    = terminal,
    fileManager = fileManager,
    menu        = menu,
    browser     = browser,
    lock        = lock,
}
