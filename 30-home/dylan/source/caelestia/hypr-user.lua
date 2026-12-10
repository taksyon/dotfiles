local vars = require("hypr-vars")



-- Default monitor conf
hl.monitor({
    output   = "eDP-1",
    mode     = "2880x1800@120",
    position = "auto",
    scale    = 1.5,
    vrr      = 0,
    cm       = "srgb",
})
-- Default monitor conf
hl.monitor({
    output   = "DP-3",
    mode     = "3840x2160@240",
    position = "auto",
    scale    = 1.6,
    vrr      = 0,
    -- cm       = "srgb",
})


-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
--      ▗     ▗
--    ▛▘▜▘▀▌▛▘▜▘▌▌▛▌  █▌▚▘█▌▛▘▛▘
--    ▄▌▐▖█▌▌ ▐▖▙▌▙▌  ▙▖▞▖▙▖▙▖▄▌
--                ▌

hl.on("hyprland.start", function()
    hl.exec_cmd("protonvpn-app --start-minimized")
    -- Tell XWayland apps to scale 1.5x (96 * 1.5 = 144 DPI)
    hl.exec_cmd("echo 'Xft.dpi: 144' | xrdb -merge")
    -- A foot terminal waiting in the scratchpad ("special" workspace, the one
    -- the 3-finger swipe up toggles). "silent" keeps it from opening the
    -- scratchpad at login.
    hl.dispatch(hl.dsp.exec_cmd("foot", { workspace = "special:special silent" }))
    -- btop waiting in the "sysmon" special workspace, so swiping sideways from
    -- the scratchpad lands on it. Same app-id/title as Caelestia's sysmon
    -- toggle (so its keybind finds this window instead of spawning another),
    -- but without Caelestia's `fish -C "exec btop"` wrapper: fish isn't installed.
    hl.dispatch(hl.dsp.exec_cmd("foot -a btop -T btop btop", { workspace = "special:sysmon silent" }))
end)

-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

-- Persistent workspaces (1-10)
for i = 1, 10 do
    hl.workspace_rule({
        workspace = tostring(i),
        persistent = true,
    })
end

-- Apps that ignore caelestia's default window opacity (entries are regexes)
-- (VS Code runs under XWayland, where its class is "Code" rather than "code")
local opaque_apps = { "[Cc]ode", "firefox", "org\\.mozilla\\.firefox", }

hl.window_rule({
    match   = { class = "^(" .. table.concat(opaque_apps, "|") .. ")$" },
    opacity = "1.0 override 1.0 override",
    opaque  = true,
})

-- Config options
hl.config({
    gestures = {
        workspace_swipe_distance                 = 700,
        workspace_swipe_cancel_ratio             = 0.15,
        workspace_swipe_min_speed_to_force       = 5,
        workspace_swipe_direction_lock           = true,
        workspace_swipe_direction_lock_threshold = 10,
        workspace_swipe_create_new               = true,
    },

    misc = {
        middle_click_paste = false,
    },

    -- Let XWayland apps render at native resolution instead of being
    -- upscaled (blurry) by the compositor; they scale themselves via Xft.dpi
    xwayland = {
        force_zero_scaling = true,
    },

    render = {
        direct_scanout = 0,
        -- Don't auto-switch the monitor to HDR when a fullscreen app requests it
        -- (causes a full modeset / display blank, e.g. fullscreening VSCode)
        cm_auto_hdr    = 0,
    },
})

-- Gestures (gestures.lua is linked next to this file in ~/.config/caelestia,
-- which hyprland.lua adds to package.path)
require("gestures")

-- Keybind & gesture cheatsheet: cheatsheet.lua writes the list for the
-- quickshell "cheatsheet" widget; the bind toggles it (kill it if it's open,
-- otherwise start it). Escape or a click outside also closes it.
-- (pcall: a missing or broken cheatsheet.lua must not stop the rest of this file)
local ok, err = pcall(require, "cheatsheet")
if not ok then hl.notification.create({ text = "cheatsheet.lua: " .. tostring(err), timeout = 5000, icon = 0 }) end
hl.bind(vars.kbCheatsheet, hl.dsp.exec_cmd("qs kill -c cheatsheet || qs -c cheatsheet -n -d"))


-- animations for closing windows
--[[ hl.animation({
    leaf = "windowsOut",
    enabled = true,
    speed = 6,
    curve = "default",
    bezier = "standard",
    style =
    "slide up"
})
hl.animation({
    leaf = "fadeOut",
    enabled = true,
    speed = 6,
    curve = "default",
    bezier = "emphasizedAccel"
}) ]]

-- Scratchpad (special workspace): rise up from the bottom when opened, keep
-- going and leave through the top when closed. The "bottom" arg pins the
-- direction for both In and Out (Hyprland's WorkspaceAnimationController).
hl.animation({
    leaf    = "specialWorkspaceIn",
    enabled = true,
    speed   = 4,
    bezier  = "emphasizedDecel",
    style   = "slidevert bottom",
})
hl.animation({
    leaf    = "specialWorkspaceOut",
    enabled = true,
    speed   = 3,
    bezier  = "emphasizedAccel",
    style   = "slidevert bottom",
})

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

-- Tor Browser: float any window opened while another Tor window already
-- exists (site popups, window.open, etc.), so it keeps the size it asked for
-- instead of being tiled and resizing the main window (letterboxing/
-- fingerprinting). The first/main window still tiles normally.
local function is_tor_browser(win)
    local class = (win and win.class or ""):lower():gsub("[%s%-_]", "")
    return class == "torbrowser"
end

local tor_windows = {}
hl.on("window.open", function(win)
    if not is_tor_browser(win) then return end
    if next(tor_windows) ~= nil then
        hl.dispatch(hl.dsp.window.float({ action = "on", window = win }))
        hl.dispatch(hl.dsp.window.center({ window = win }))
    end
    tor_windows[win.stable_id] = true
end)
hl.on("window.close", function(win)
    if win then tor_windows[win.stable_id] = nil end
end)
