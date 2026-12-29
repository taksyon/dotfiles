-- nix/home/main-user/programs/hyprland/conf/looks.lua
-- Layout, gaps, borders, blur, shadows, groups and animations. The values
-- are in conf/vars.lua; the colours come from the scheme (conf/colours.lua).

local vars = require("conf.vars")

hl.config({
    general = {
        layout          = "dwindle",

        allow_tearing   = false, -- lets the `immediate` window rule work

        gaps_workspaces = vars.workspaceGaps,
        gaps_in         = vars.windowGapsIn,
        gaps_out        = vars.windowGapsOut,
        border_size     = vars.windowBorderSize,
    },

    dwindle = {
        preserve_split = true,
        smart_split    = false,
        smart_resizing = true,
    },

    scrolling = {
        fullscreen_on_one_column = true,
        focus_fit_method         = 1,
        column_width             = 0.5,
        follow_focus             = true,
        follow_min_visible       = 0.0,
        explicit_column_widths   = "0.35, 0.5, 0.65, 1.0",
    },

    decoration = {
        rounding       = vars.windowRounding,
        rounding_power = vars.windowRoundingPower,


        blur = {
            enabled           = vars.blurEnabled,
            xray              = vars.blurXray,
            special           = vars.blurSpecialWs,
            ignore_opacity    = true, -- blur behind see-through windows
            new_optimizations = true,
            popups            = vars.blurPopups,
            input_methods     = vars.blurInputMethods,
            size              = vars.blurSize,
            passes            = vars.blurPasses,
        },

        shadow = {
            enabled      = vars.shadowEnabled,
            range        = vars.shadowRange,
            render_power = vars.shadowRenderPower,
        },
    },

    group = {
        groupbar = {
            font_family               = "Hack Mono NF",
            font_size                 = 15,
            gradients                 = true,
            gradient_round_only_edges = false,
            gradient_rounding         = 5,
            height                    = 25,
            indicator_height          = 0,
            gaps_in                   = 3,
            gaps_out                  = 3,
        },
    },

    misc = {
        animate_manual_resizes       = false,
        animate_mouse_windowdragging = false,

        disable_hyprland_logo        = true,
        force_default_wallpaper      = 0,
        -- No random splash message ("message of the day") on the background
        disable_splash_rendering     = true,
        -- Plain black behind the wallpaper
        background_color             = "rgb(000000)",

        on_focus_under_fullscreen    = 2,
        allow_session_lock_restore   = true,
        middle_click_paste           = true,
        focus_on_activate            = true,
        session_lock_xray            = true,

        mouse_move_enables_dpms      = true,
        key_press_enables_dpms       = true,

        -- Hyprland plays the terminal bell (e.g. zsh's Tab-completion beep)
        -- itself, and its "default" ignores the sound theme, so it always
        -- played freedesktop's. Point it at Ocean's (home/main-user/sounds
        -- installs it on every host). "none" would mute it.
        -- criticality-shell sets this to "none" at runtime and rings its own
        -- bell while its sounds have the floor (sounds.source = "shell").
        bell_sound                   = "/etc/profiles/per-user/" ..
            (os.getenv("USER") or "") .. "/share/sounds/ocean/stereo/bell-window-system.oga",
    },

    -- Let XWayland apps render at native resolution instead of being
    -- upscaled (blurry) by the compositor; they scale themselves via Xft.dpi
    -- (conf/autostart.lua)
    xwayland = {
        force_zero_scaling = true,
    },

    render = {
        direct_scanout = 0,
        -- Don't auto-switch the monitor to HDR when a fullscreen app requests it
        -- (causes a full modeset / display blank, e.g. fullscreening VSCode)
        cm_auto_hdr    = 0,
    },

    animations = {
        enabled = true,
    },

    debug = {
        error_position = 1,
        -- Also send Hyprland's log to stdout, which uwsm puts in the journal
        -- (journalctl --user -t uwsm_hyprland.desktop -b -1). The file log under
        -- /run/user is gone after a reboot, which is usually when it's needed.
        enable_stdout_logs = true,
    },
})

-- What is in the scheme's colours. By itself, so that the shell can have it
-- done again when its scheme changes, without a reload of the whole config
-- (which would make every bind and gesture anew, and put a screen's scale
-- back): it calls criticalityRecolour() over `hyprctl eval`.
local function recolour()
    local v, scheme = require("conf.vars"), require("conf.colours")
    hl.config({
        general = {
            col = {
                active_border   = v.activeWindowBorderColour,
                inactive_border = v.inactiveWindowBorderColour,
            },
        },
        decoration = {
            shadow = { color = v.shadowColour },
        },
        group = {
            col = {
                border_active          = v.activeWindowBorderColour,
                border_inactive        = v.inactiveWindowBorderColour,
                border_locked_active   = v.activeWindowBorderColour,
                border_locked_inactive = v.inactiveWindowBorderColour,
            },
            groupbar = {
                text_color = "rgb(" .. scheme.onPrimary .. ")",
                col        = {
                    active          = "rgba(" .. scheme.primary .. "d4)",
                    inactive        = "rgba(" .. scheme.outline .. "d4)",
                    locked_active   = "rgba(" .. scheme.primary .. "d4)",
                    locked_inactive = "rgba(" .. scheme.secondary .. "d4)",
                },
            },
        },
    })
end
recolour()

function _G.criticalityRecolour()
    -- (vars.lua makes its colours of the scheme's: both are read again)
    package.loaded["conf.colours"] = nil
    package.loaded["conf.vars"]    = nil
    recolour()
end

-- Animation curves
hl.curve("specialWorkSwitch", { type = "bezier", points = { { 0.05, 0.7 }, { 0.1, 1 } } })
hl.curve("emphasizedAccel", { type = "bezier", points = { { 0.3, 0 }, { 0.8, 0.15 } } })
hl.curve("emphasizedDecel", { type = "bezier", points = { { 0.05, 0.7 }, { 0.1, 1 } } })
hl.curve("standard", { type = "bezier", points = { { 0.2, 0 }, { 0, 1 } } })

hl.animation({ leaf = "layersIn", enabled = true, speed = 5, bezier = "emphasizedDecel", style = "slide" })
hl.animation({ leaf = "layersOut", enabled = true, speed = 4, bezier = "emphasizedAccel", style = "slide" })
hl.animation({ leaf = "fadeLayers", enabled = true, speed = 5, bezier = "standard" })

hl.animation({ leaf = "windowsIn", enabled = true, speed = 5, bezier = "emphasizedDecel" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 3, bezier = "emphasizedAccel" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 6, bezier = "standard" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 5, bezier = "standard" })

-- (the special workspaces' own In/Out animations are set in conf/gestures.lua,
-- since its swipe flips their direction)
hl.animation({
    leaf    = "specialWorkspace",
    enabled = true,
    speed   = 4,
    bezier  = "specialWorkSwitch",
    style   = "slidefadevert 15%"
})
hl.animation({ leaf = "fade", enabled = true, speed = 6, bezier = "standard" })
hl.animation({ leaf = "fadeDim", enabled = true, speed = 6, bezier = "standard" })
hl.animation({ leaf = "border", enabled = true, speed = 6, bezier = "standard" })
