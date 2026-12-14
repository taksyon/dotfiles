local vars = require("hypr-vars")

-- Per-host monitor rules. Laptops all call their panel "eDP-1", so each
-- host's screens are set up in monitors/<hostname>.lua, which caelestia.nix
-- links here as hypr-monitors.lua (monitors/default.lua if the host has none).
local ok_mon, monitors = pcall(require, "hypr-monitors")
if not ok_mon then
    hl.notification.create({ text = "hypr-monitors.lua: " .. tostring(monitors), timeout = 5000, icon = 0 })
    monitors = {}
end


-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
--      ▗     ▗
--    ▛▘▜▘▀▌▛▘▜▘▌▌▛▌  █▌▚▘█▌▛▘▛▘
--    ▄▌▐▖█▌▌ ▐▖▙▌▙▌  ▙▖▞▖▙▖▙▖▄▌
--                ▌

hl.on("hyprland.start", function()
    hl.exec_cmd("protonvpn-app --start-minimized")
    -- Tell XWayland apps how much to scale (96 * monitor scale; set per host
    -- in monitors/<hostname>.lua)
    hl.exec_cmd("echo 'Xft.dpi: " .. tostring(monitors.xftDpi or 144) .. "' | xrdb -merge")
    -- A foot terminal waiting in the scratchpad ("special" workspace, the one
    -- the 3-finger swipe up toggles). "silent" keeps it from opening the
    -- scratchpad at login.
    hl.dispatch(hl.dsp.exec_cmd("foot", { workspace = "special:special silent" }))
    -- btop waiting in the "sysmon" special workspace, so swiping sideways from
    -- the scratchpad lands on it. Same app-id/title as Caelestia's sysmon
    -- toggle (so its keybind finds this window instead of spawning another),
    -- but without Caelestia's `fish -C "exec btop"` wrapper: fish isn't installed.
    hl.dispatch(hl.dsp.exec_cmd("foot -a btop -T btop btop", { workspace = "special:sysmon silent" }))
    hl.dispatch(hl.dsp.exec_cmd("foot -a yazi -T yazi yazi", { workspace = "special:explorer silent" }))
end)

-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

-- Persistent workspaces (1-10)
for i = 1, 10 do
    hl.workspace_rule({
        workspace = tostring(i),
        persistent = true,
    })
end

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
        -- No random splash message ("message of the day") on the background
        disable_splash_rendering = true,
        -- Plain black behind the wallpaper instead of Caelestia's
        -- scheme.surfaceContainer grey
        background_color = "rgb(000000)",
        -- Hyprland plays the terminal bell (e.g. zsh's Tab-completion beep)
        -- itself, and its "default" ignores the sound theme, so it always
        -- played freedesktop's. Point it at Ocean's (home/dylan/sounds installs it
        -- on every host). "none" would mute it.
        bell_sound = "/etc/profiles/per-user/" .. (os.getenv("USER") or "") .. "/share/sounds/ocean/stereo/bell-window-system.oga",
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

    -- Also send Hyprland's log to stdout, which uwsm puts in the journal
    -- (journalctl --user -t uwsm_hyprland.desktop -b -1). The file log under
    -- /run/user is gone after a reboot, which is usually when it's needed.
    debug = {
        enable_stdout_logs = true,
    },
})

-- Touchpad scroll speed for every app window. Window rules don't apply to
-- layer surfaces (Caelestia's shell, the cheatsheet), so those keep the global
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

-- satty (criticality-shell's screenshot editor, from the preview's EDIT key):
-- float it, centred (Caelestia centres floats) and big enough to draw on
hl.window_rule({
    match = { class = "^(com\\.gabm\\.satty)$" },
    float = true,
    size  = "(monitor_w*0.7) (monitor_h*0.75)",
})

-- Don't go idle (lock, screens off, sleep: hypridle) while visual media is
-- up. Caelestia's rules.lua already inhibits for Steam, Lutris and gamescope
-- games, and Firefox/mpv inhibit on their own while video plays. Added here:
-- any fullscreen window (fullscreen video, games launched some other way),
-- and games that sometimes run windowed. All "always", so they can't clash
-- with the game tag's. fullscreen_state_internal = 2 is real fullscreen only:
-- `fullscreen = true` also matches maximized windows, so a maximized
-- terminal would never lock.
hl.window_rule({
    match        = { fullscreen_state_internal = 2 },
    idle_inhibit = "always",
})
hl.window_rule({
    match        = { class = "(?i)(minecraft.*|starcitizen\\.exe)" },
    idle_inhibit = "always",
})

-- Gestures (gestures.lua is linked next to this file in ~/.config/caelestia,
-- which hyprland.lua adds to package.path)
require("gestures")

-- Keybind & gesture cheatsheet: cheatsheet.lua writes the list
-- ($XDG_RUNTIME_DIR/hypr-cheatsheet.json) on every reload; criticality-shell's
-- OPERATING PROCEDURES card shows it, or under Caelestia the quickshell
-- "cheatsheet" widget (the bind is further down, with criticality-shell's).
-- (pcall: a missing or broken cheatsheet.lua must not stop the rest of this file)
local ok, err = pcall(require, "cheatsheet")
if not ok then hl.notification.create({ text = "cheatsheet.lua: " .. tostring(err), timeout = 5000, icon = 0 }) end

-- Volume keys: Caelestia's binds, plus the sound theme's volume tick after
-- each step (event-sound comes from home/dylan/sounds). Rebound rather than
-- adding a second bind, so the tick plays at the new volume. The touchpad
-- twist in gestures.lua stays silent: it steps too often for a tick.
local function volume_bind(key, change)
    hl.unbind(key)
    hl.bind(key, hl.dsp.exec_cmd(
        "wpctl set-mute @DEFAULT_AUDIO_SINK@ 0; wpctl set-volume -l " .. (vars.volumeMax / 100) ..
        " @DEFAULT_AUDIO_SINK@ " .. vars.volumeStep .. "%" .. change .. "; event-sound audio-volume-change"
    ), { locked = true, repeating = true })
end
volume_bind("XF86AudioRaiseVolume", "+")
volume_bind("XF86AudioLowerVolume", "-")

-- The launcher and brightness keys go to whichever shell is running:
-- Caelestia's and criticality-shell (pkgs/criticality-shell) each answer only
-- their own global shortcuts, so each key sends both and the one that's up
-- answers. criticality-shell's level gauges show the brightness change.
local function either_shell(name)
    return function()
        hl.dispatch(hl.dsp.global("caelestia:" .. name))
        hl.dispatch(hl.dsp.global("criticality:" .. name))
    end
end
-- a tap of Super fires on release, as in Caelestia's keybinds.lua
local super_tap = vars.kbLauncher:gsub("%s+", ""):lower() == "super+super_l"
hl.unbind(vars.kbLauncher)
hl.bind(vars.kbLauncher, either_shell("launcher"), super_tap and { release = true } or nil)
for key, name in pairs({ XF86MonBrightnessUp = "brightnessUp", XF86MonBrightnessDown = "brightnessDown" }) do
    hl.unbind(key)
    hl.bind(key, either_shell(name), { locked = true, repeating = true })
end
-- The rest of Caelestia's shell binds, to both shells as well: both define
-- these names (criticality-shell: services/ShellState.qml, modules/lock).
local function rebind(keys, action, flags)
    for _, key in ipairs(type(keys) == "table" and keys or { keys }) do
        hl.unbind(key)
        hl.bind(key, action, flags)
    end
end
rebind(vars.kbLock, either_shell("lock"))
rebind(vars.kbSession, either_shell("session"))
rebind(vars.kbScreenshotRegion, either_shell("screenshot"))
rebind({ vars.kbMediaToggle, "XF86AudioPlay", "XF86AudioPause" }, either_shell("mediaToggle"), { locked = true })
rebind({ vars.kbMediaNext, "XF86AudioNext" }, either_shell("mediaNext"), { locked = true })
rebind({ vars.kbMediaPrev, "XF86AudioPrev" }, either_shell("mediaPrev"), { locked = true })
rebind({ vars.kbMediaStop, "XF86AudioStop" }, either_shell("mediaStop"), { locked = true })
-- Recording: Caelestia's binds run `caelestia record`, which needs
-- gpu-screen-recorder (not installed); criticality-shell records with
-- wf-recorder (its control panel, or these). Pressing again stops it.
rebind(vars.kbRecord, hl.dsp.global("criticality:record"))
rebind(vars.kbRecordSound, hl.dsp.global("criticality:recordSound"))
rebind(vars.kbRecordRegion, hl.dsp.global("criticality:recordRegion"))
-- criticality-shell's own panels on Caelestia's keys: the emoji picker
-- (Caelestia ran fuzzel), and the notification log, to whichever shell is up.
rebind(vars.kbEmoji, hl.dsp.global("criticality:emoji"))
-- the same picker, opened on the Unicode symbols
rebind("SUPER + SHIFT + Period", hl.dsp.global("criticality:symbols"))
rebind(vars.kbShowSidebar, either_shell("sidebar"))
rebind(vars.kbClearNotifs, either_shell("clearNotifs"), { locked = true })
-- Kill / restart / restore-lock for criticality-shell as well. Its instance
-- is found by process, not `crit-shell kill`: Quickshell matches instances by
-- the config's path, which a rebuild moves. ([q] keeps the pattern from
-- matching the shell running it.) Restart restarts whichever shell is up, and
-- starts criticality-shell if neither is. exec_cmd already runs its string
-- with /bin/sh -c: don't wrap these in another sh -c, whose quoting let the
-- outer shell expand $(seq 30) into newlines and broke the script.
local crit_running = "pgrep -f '[q]uickshell.*/share/criticality-shell' >/dev/null"
local crit_stop = "pkill -f '[q]uickshell.*/share/criticality-shell'; "
    .. "i=0; while " .. crit_running .. " && [ $i -lt 30 ]; do sleep 0.1; i=$((i+1)); done"
local release = { release = true }
rebind("CTRL + SUPER + SHIFT + R", hl.dsp.exec_cmd(crit_stop .. "; caelestia shell -k"), release)
rebind("CTRL + SUPER + ALT + R", hl.dsp.exec_cmd("if " .. crit_running .. "; then " .. crit_stop
    .. "; crit-shell -d; elif pgrep -f '[q]uickshell.*caelestia' >/dev/null; then caelestia shell -r -d; else crit-shell -d; fi"), release)
rebind(vars.kbRestoreLock, function()
    -- Caelestia's lock, if it's up (its own bind started it too, which
    -- would now run two shells)
    hl.dispatch(hl.dsp.global("caelestia:lock"))
    -- criticality-shell's: start it if it's gone, then lock once it's up
    hl.dispatch(hl.dsp.exec_cmd("if ! " .. crit_running .. "; then crit-shell -d; sleep 2; crit-shell ipc call lock lock; fi"))
    hl.dispatch(hl.dsp.global("criticality:lock"))
end, { locked = true })
-- The cheatsheet: criticality-shell's card when it's up (its global shortcut
-- reaches it even from an older build, which `crit-shell ipc` misses);
-- otherwise toggle the standalone widget (kill it if it's open, else start it).
-- Escape or a click outside closes either.
rebind(vars.kbCheatsheet, function()
    hl.dispatch(hl.dsp.global("criticality:cheatsheet"))
    hl.dispatch(hl.dsp.exec_cmd("if ! " .. crit_running .. "; then qs kill -c cheatsheet || qs -c cheatsheet -n -d; fi"))
end)
-- Print freezes the screen for a screenshot: Caelestia's screenshotFreeze or
-- criticality-shell's shutter, whichever shell is up. criticality-shell opens
-- the shot in its preview (copy / save / edit); nothing is saved on its own.
hl.unbind(vars.kbScreenshotFreeze)
hl.bind(vars.kbScreenshotFreeze, function()
    hl.dispatch(hl.dsp.global("caelestia:screenshotFreeze"))
    hl.dispatch(hl.dsp.global("criticality:screenshot"))
end)
-- the whole focused screen / the active window, straight into the preview
-- (criticality-shell only). Super+Shift+S was Caelestia's full-screen shot.
hl.unbind(vars.kbScreenshotScreen)
hl.bind(vars.kbScreenshotScreen, hl.dsp.global("criticality:screenshotScreen"))
hl.unbind(vars.kbScreenshotWindow)
hl.bind(vars.kbScreenshotWindow, hl.dsp.global("criticality:screenshotWindow"))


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

-- Scratchpad (special workspace) animations live in gestures.lua
-- (special_anim), since the special-workspace swipe flips their direction.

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
