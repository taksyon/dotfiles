-- nix/home/main-user/programs/hyprland/conf/input.lua
-- Keyboard, touchpad and gestures settings. The gestures themselves are in
-- conf/gestures.lua.

local vars = require("conf.vars")

hl.config({
    input = {
        kb_layout          = "us",
        numlock_by_default = false,
        repeat_delay       = 250,
        repeat_rate        = 35,
        focus_on_close     = 1,

        touchpad           = {
            natural_scroll       = true,
            disable_while_typing = vars.touchpadDisableTyping,
            scroll_factor        = vars.touchpadScrollFactor,
        },
    },

    binds = {
        scroll_event_delay = 0,
    },

    cursor = {
        hotspot_padding = 1,
    },

    gestures = {
        workspace_swipe_distance                 = 700,
        workspace_swipe_cancel_ratio             = 0.15,
        workspace_swipe_min_speed_to_force       = 5,
        workspace_swipe_direction_lock           = true,
        workspace_swipe_direction_lock_threshold = 10,
        workspace_swipe_create_new               = true,
    },
})

-- Touchpad scroll speed for every app window. Window rules don't apply to
-- layer surfaces (criticality-shell), so those keep the global
-- input:touchpad:scroll_factor (vars.touchpadScrollFactor).
hl.window_rule({
    match           = { class = ".*" },
    scroll_touchpad = vars.touchpadWindowScrollFactor,
})
-- foot windows: their class is foot's app-id, set with -a for the yazi and
-- btop special workspaces.
hl.window_rule({
    match           = { class = "^(foot|footclient|yazi|btop)$" },
    scroll_touchpad = vars.touchpadTerminalScrollFactor,
})

-- Kinetic scrolling (vars.kineticScroll): the hypr-kinetic-scroll plugin,
-- at the path Home Manager writes to ~/.config/hypr/kinetic-scroll.lua
-- (../default.nix; no file, no plugin). Every load of the config names it
-- again, or Hyprland unloads it: that is how false turns it off.
local kinetic_note = (os.getenv("XDG_CONFIG_HOME") or ((os.getenv("HOME") or "") .. "/.config"))
    .. "/hypr/kinetic-scroll.lua"
if vars.kineticScroll then
    local ok, path = pcall(dofile, kinetic_note)
    local found = ok and type(path) == "string" and io.open(path)
    if found then
        found:close()
        hl.plugin.load(path)
    end
end
-- Its settings, once it is loaded: at login the config is read once before
-- any plugin is, and its keys are unknown until then. (Lua names them with
-- an underscore: the plugin's plugin:kinetic-scroll:* is plugin.kinetic_scroll.*)
local kinetic = vars.kineticScroll and hl.plugin and hl.plugin.kinetic_scroll
if kinetic then
    local factor = vars.touchpadScrollFactor
    hl.config({
        plugin = {
            kinetic_scroll = {
                enabled          = 1,
                decel            = vars.kineticScrollGlide,
                -- The plugin measures the fingers before any scroll factor
                -- and sends its own steps times the global one, while app
                -- windows get the fingers times touchpadWindowScrollFactor:
                -- this makes the coast start from the speed the window saw.
                delta_multiplier = vars.kineticScrollPush * vars.touchpadWindowScrollFactor / (factor > 0 and factor or 1),
            },
        },
    })
    for _, class in ipairs(vars.kineticScrollOff or {}) do
        kinetic.disable(class)
    end
end

-- Minecraft takes WASD and the mouse at once: let the touchpad work while
-- typing there, and only there.
local function is_minecraft(win)
    if not win then return false end
    local class = (win.class or ""):lower()
    local title = (win.title or ""):lower()
    return class:find("^minecraft") ~= nil or title:find("^minecraft") ~= nil
end

local dwt_off = false
local function update_touchpad_dwt(win)
    local want_off = is_minecraft(win)
    if want_off == dwt_off then return end
    dwt_off = want_off
    hl.config({
        input = {
            touchpad = {
                disable_while_typing = (not want_off) and vars.touchpadDisableTyping,
            },
        },
    })
end

hl.on("window.active", update_touchpad_dwt)
-- Minecraft sets its title after mapping, so re-check on title/class changes
local function recheck_if_active(win)
    local active = hl.get_active_window()
    if win and active and win.address == active.address then
        update_touchpad_dwt(win)
    end
end
hl.on("window.title", recheck_if_active)
hl.on("window.class", recheck_if_active)
