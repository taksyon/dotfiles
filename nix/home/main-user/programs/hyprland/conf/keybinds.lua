-- nix/home/main-user/programs/hyprland/conf/keybinds.lua
-- Every keybind. The keys themselves are in conf/vars.lua (kb*); the
-- cheatsheet (conf/cheatsheet.lua) lists them from there too.

local vars = require("conf.vars")
local fn   = require("conf.lib")

-- Flags
local locked           = { locked = true }
local mouse            = { mouse = true }
local repeating        = { repeating = true }
local locked_repeating = { locked = true, repeating = true }

local function normalise_keybind(key)
    return key:gsub("%s+", ""):lower()
end

local function valid_keybind(key)
    return type(key) == "string" and key:match("%S") ~= nil
end

local function repeating_unless_mouse(key)
    return not normalise_keybind(key):find("mouse", 1, true) and repeating or nil
end

local function flatten_keybinds(keybinds, keys)
    keys = keys or {}
    if type(keybinds) == "table" then
        for _, keybind in pairs(keybinds) do
            flatten_keybinds(keybind, keys)
        end
    elseif valid_keybind(keybinds) then
        keys[#keys + 1] = keybinds
    end
    return keys
end

local function create_bind(keybinds, action, flags)
    local get_flags = type(flags) == "function" and flags or function()
        return flags
    end
    for _, key in ipairs(flatten_keybinds(keybinds)) do
        hl.bind(key, action, get_flags(key))
    end
end

local function extend_keybind(base, suffix)
    return valid_keybind(base) and base .. " + " .. suffix or nil
end

-- A list of keys: one key, a list, or nothing ("", false)
local function keys(...)
    return flatten_keybinds({ ... })
end


---------------------------
---- criticality-shell ----
---------------------------
-- The shell's own global shortcuts (and starting it with Hyprland):
-- criticality.lua comes with the shell (programs.criticality-shell.hyprland).

local crit = require("criticality")
-- Alt+Tab is the shell's window switcher where the shell has one; with an
-- older build of it the keys cycle the windows, as they did
local has_switcher = crit.keys.switcher ~= nil

crit.setup({
    keys = {
        switcher         = has_switcher and keys(vars.kbWindowCycleNext) or nil,
        switcherBack     = has_switcher and keys(vars.kbWindowCyclePrev) or nil,
        launcher         = keys(vars.kbLauncher),
        lock             = keys(vars.kbLock),
        restoreLock      = keys(vars.kbRestoreLock),
        session          = keys(vars.kbSession),
        sidebar          = keys(vars.kbShowSidebar),
        clearNotifs      = keys(vars.kbClearNotifs),
        dashboard        = keys(vars.kbShowPanels),
        calendar         = keys(vars.kbCalendar),
        cheatsheet       = keys(vars.kbCheatsheet),
        tools            = keys(vars.kbTools),
        -- (a shell from before the pick mode has no such key)
        pick             = crit.keys.pick ~= nil and keys(vars.kbPick) or nil,
        apps             = keys(vars.kbApps),
        clipboard        = keys(vars.kbClipboard),
        emoji            = keys(vars.kbEmoji),
        symbols          = keys(vars.kbSymbols),
        screenshot       = keys(vars.kbScreenshotFreeze, vars.kbScreenshotRegion),
        screenshotScreen = keys(vars.kbScreenshotScreen),
        screenshotWindow = keys(vars.kbScreenshotWindow),
        record           = keys(vars.kbRecord),
        recordSound      = keys(vars.kbRecordSound),
        recordRegion     = keys(vars.kbRecordRegion),
        mediaToggle      = keys(vars.kbMediaToggle, "XF86AudioPlay", "XF86AudioPause"),
        mediaNext        = keys(vars.kbMediaNext, "XF86AudioNext"),
        mediaPrev        = keys(vars.kbMediaPrev, "XF86AudioPrev"),
        mediaStop        = keys(vars.kbMediaStop, "XF86AudioStop"),
        -- the shell's own editor, where vars.editor asks for it
        editor           = vars.editor == "shell" and keys(vars.kbEditor) or nil,
    },
    -- can turn off shapes plugin here with plugin = false
    -- plugin = false,
})

----------------
---- Screen ----
----------------
-- The scale of the screen under the pointer, a step up or down. It is set
-- on the running Hyprland only: a restart, or a reload of this config, puts
-- back what screens.lua says. Hyprland takes only scales that divide the
-- screen into whole logical pixels (in 1/120ths), so the steps are the
-- valid scales at least 0.04 apart: 1.5, 1.6, 1.667, 1.8, 1.875, 2 on a
-- 2880x1800 panel.

-- With more than one screen, a new scale changes where they meet: the
-- screens are laid out again so those that touched still do, each centred
-- on the side it shares (fn.arrange_screens), the largest staying put.

-- The rule that sets `mon` as it is configured (screens.lua), or one made
-- from how it runs now
local function screen_rule(mon)
    local ok, screens = pcall(require, "screens")
    for _, screen in ipairs(ok and type(screens) == "table" and screens or {}) do
        if screen.output == mon.name then
            local rule = {}
            for key, value in pairs(screen) do
                if key ~= "primary" and key ~= "touch" then rule[key] = value end
            end
            return rule
        end
    end
    return {
        output = mon.name,
        mode   = string.format("%dx%d@%.3f", mon.width, mon.height, mon.refresh_rate),
    }
end

-- A screen's size in logical pixels at `scale`
local function logical(mon, scale)
    local w, h = mon.width / scale, mon.height / scale
    if mon.transform % 2 == 1 then w, h = h, w end
    return { w = math.floor(w + 0.5), h = math.floor(h + 0.5) }
end

local function zoom_screen(direction)
    return function()
        local mon = hl.get_monitor_at_cursor() or hl.get_active_monitor()
        if not mon then return end
        local now = math.floor(mon.scale * 120 + 0.5)
        local to
        for k = now + direction, direction > 0 and 360 or 60, direction do
            if (mon.width * 120) % k == 0 and (mon.height * 120) % k == 0
                and math.abs(k - now) >= 5 then
                to = k
                break
            end
        end
        if not to then return end

        local live, all = {}, {}
        for _, m in ipairs(hl.get_monitors()) do
            if m.enabled ~= false and not m.is_mirror then
                local size = logical(m, m.scale)
                all[#all + 1] = { name = m.name, x = m.x, y = m.y, w = size.w, h = size.h }
                live[m.name] = m
            end
        end
        local at = #all > 1 and fn.arrange_screens(all, { [mon.name] = logical(mon, to / 120) }) or {}

        for name, m in pairs(live) do
            local here = at[name] or { x = m.x, y = m.y }
            if name == mon.name or here.x ~= m.x or here.y ~= m.y then
                local rule = screen_rule(m)
                -- (a screen scaled earlier keeps that scale, not screens.lua's)
                rule.scale = name == mon.name and to / 120 or m.scale
                if #all > 1 or not rule.position then
                    rule.position = string.format("%dx%d", here.x, here.y)
                end
                hl.monitor(rule)
            end
        end
        hl.notification.create({
            text    = string.format("%s scale %.3g", mon.name, to / 120),
            timeout = 1500,
            icon    = 1,
        })
    end
end

create_bind(vars.kbScreenZoomIn, zoom_screen(1))
create_bind(vars.kbScreenZoomOut, zoom_screen(-1))


--------------------
---- Workspaces ----
--------------------

for i = 1, 10 do
    local key = i % 10 -- 10 maps to key 0
    create_bind(extend_keybind(vars.kbGoToWs, key), fn.wsaction("focus", "", i))
    create_bind(extend_keybind(vars.kbMoveWinToWs, key), fn.wsaction("move", "", i))
    create_bind(extend_keybind(vars.kbGoToWsGroup, key), fn.wsaction("focus", "group", i))
    create_bind(extend_keybind(vars.kbMoveWinToWsGroup, key), fn.wsaction("move", "group", i))
    create_bind(extend_keybind(vars.kbMoveWinToWsSilent, key), fn.wsaction("move_silent", "", i))
end

-- Go to workspace -1/+1
create_bind(vars.kbPrevWs, hl.dsp.focus({ workspace = "-1" }), repeating_unless_mouse)
create_bind(vars.kbNextWs, hl.dsp.focus({ workspace = "+1" }), repeating_unless_mouse)

-- Go to workspace group -1/+1
create_bind(vars.kbPrevWsGroup, hl.dsp.focus({ workspace = "-10" }), repeating_unless_mouse)
create_bind(vars.kbNextWsGroup, hl.dsp.focus({ workspace = "+10" }), repeating_unless_mouse)

-- Move window to workspace -1/+1
create_bind(vars.kbMoveWinToWsNext, hl.dsp.window.move({ workspace = "+1" }), repeating_unless_mouse)
create_bind(vars.kbMoveWinToWsPrev, hl.dsp.window.move({ workspace = "-1" }), repeating_unless_mouse)

-- Move window to/from the scratchpad
create_bind(vars.kbMoveWinToWsSpecial, hl.dsp.window.move({ workspace = "special:special" }))
create_bind(vars.kbMoveWinFromWsSpecial, hl.dsp.window.move({ workspace = "e+0" }))

-- Special workspace toggles (their apps: vars.specialApps)
create_bind(vars.kbSpecialWs, fn.toggle("specialws"))
create_bind(vars.kbSystemMonitorWs, fn.toggle("sysmon"))
create_bind(vars.kbMusicWs, fn.toggle("music"))
create_bind(vars.kbCommunicationWs, fn.toggle("communication"))
create_bind(vars.kbTodoWs, fn.toggle("todo"))


-----------------
---- Windows ----
-----------------

-- Groups (tabs)
if not has_switcher then
    create_bind(vars.kbWindowCycleNext, hl.dsp.window.cycle_next(), repeating)
    create_bind(vars.kbWindowCyclePrev, hl.dsp.window.cycle_next({ next = false }), repeating)
end
create_bind(vars.kbWindowGroupCycleNext, hl.dsp.group.next(), repeating)
create_bind(vars.kbWindowGroupCyclePrev, hl.dsp.group.prev(), repeating)
create_bind(vars.kbToggleGroup, hl.dsp.group.toggle())
create_bind(vars.kbUngroup, hl.dsp.window.move({ out_of_group = true }))
create_bind(vars.kbGroupLockActive, hl.dsp.group.lock())

-- Focus / swap in a direction
for _, dir in ipairs({ "left", "right", "up", "down" }) do
    create_bind("SUPER + " .. dir, hl.dsp.focus({ direction = dir }))
    create_bind("SUPER + SHIFT + " .. dir, hl.dsp.window.move({ direction = dir }))
end

create_bind(vars.kbWindowDecreaseWidth, fn.resize_active_window(-10, 0), repeating)
create_bind(vars.kbWindowIncreaseWidth, fn.resize_active_window(10, 0), repeating)
create_bind(vars.kbWindowDecreaseHeight, fn.resize_active_window(0, -10), repeating)
create_bind(vars.kbWindowIncreaseHeight, fn.resize_active_window(0, 10), repeating)

create_bind({ vars.kbMoveWindow, "SUPER + mouse:272" }, hl.dsp.window.drag(), mouse)
create_bind({ vars.kbResizeWindow, "SUPER + mouse:273" }, hl.dsp.window.resize(), mouse)
create_bind(vars.kbCenterWindow, hl.dsp.window.center())
create_bind(vars.kbNormalizeWindow, function()
    hl.dispatch(hl.dsp.window.resize(fn.resize_by_screen(55, 70)))
    hl.dispatch(hl.dsp.window.center())
end)
create_bind(vars.kbWindowPip, function()
    local a = hl.get_active_window()
    if a then
        local pip = fn.move_actions(a) or {}
        if not a.floating then table.insert(pip, 1, hl.dsp.window.float()) end
        table.insert(pip, hl.dsp.window.pin({ action = "on", window = "address:" .. a.address }))
        for _, x in ipairs(pip) do
            hl.dispatch(x)
        end
    end
end)
create_bind(vars.kbPinWindow, hl.dsp.window.pin())
create_bind(vars.kbWindowFullscreen, hl.dsp.window.fullscreen({ mode = "fullscreen" }))
create_bind(vars.kbWindowBorderedFullscreen, hl.dsp.window.fullscreen({ mode = "maximized" }))
-- A window taken off the tiles comes out at a quarter of the screen,
-- centred (fn.toggle_float)
create_bind(vars.kbToggleWindowFloating, fn.toggle_float)
-- A shell panel that is out (the calendar, the dashboard, the tool rack,
-- the screenshot preview, ...) is what closes; with none out, or no shell
-- to ask, the window: through crit.close, so the shell's SCRAM plugin (when
-- loaded) plays over it first. An older criticality.lua has no close().
create_bind(vars.kbCloseWindow, hl.dsp.exec_cmd(
    "crit-shell ipc call panels dismiss 2>/dev/null | grep -q closed"
    .. " || hyprctl eval 'local c = require(\"criticality\"); if c.close then c.close() else hl.dispatch(hl.dsp.window.close()) end'"))


--------------
---- Apps ----
--------------

-- An app started from a key counts toward the launcher's "most used", as
-- one started from the launcher does: the shell is told on the side (no
-- wait, and nothing lost without a shell), then the app starts.
local function counted(cmd)
    local quoted = "'" .. (cmd:gsub("'", "'\\''")) .. "'"
    return hl.dsp.exec_cmd("(crit-shell ipc call launcher launched " .. quoted .. " >/dev/null 2>&1 &); " .. cmd)
end

create_bind(vars.kbTerminal, counted(vars.terminal))
create_bind(vars.kbBrowser, counted(vars.browser))
-- "shell" for the editor or the file manager is the shell's own: the editor
-- has a key of the shell's (crit.setup above), the file manager is asked for
if vars.editor ~= "shell" then
    create_bind(vars.kbEditor, counted(vars.editor))
end
if vars.fileExplorer == "shell" then
    create_bind(vars.kbFileExplorer, hl.dsp.exec_cmd("crit-shell ipc call files toggle"))
else
    create_bind(vars.kbFileExplorer, counted(vars.fileExplorer))
end
create_bind(vars.kbAudioSettings, counted(vars.audioSettings))
if valid_keybind(vars.starApp) then
    create_bind(vars.kbStarApp, counted(vars.starApp))
end

-- The favourites key: a shortcut pressed in the active window, since apps
-- don't act on the key itself (vars.favoritesShortcut, favoritesByClass)
create_bind(vars.kbFavorites, function()
    local win = hl.get_active_window()
    local class = win and tostring(win.class or ""):lower() or ""
    local shortcut = vars.favoritesShortcut
    for name, s in pairs(vars.favoritesByClass or {}) do
        if class:find(name:lower(), 1, true) then shortcut = s end
    end
    if win and shortcut and shortcut.key then
        hl.dispatch(hl.dsp.send_shortcut({ mods = shortcut.mods or "", key = shortcut.key }))
    end
end)


-------------------
---- Utilities ----
-------------------

create_bind(vars.kbColorPicker, hl.dsp.exec_cmd("hyprpicker -a"))

-- The clipboard history itself is the shell's (kbClipboard, above);
-- conf/autostart.lua records it with cliphist
create_bind(
    vars.kbClipboardPasteLatest,
    hl.dsp.exec_cmd('sleep 0.5s && ydotool type -d 1 "$(cliphist list | head -1 | cliphist decode)"'),
    locked
)

-- Sleep
create_bind(vars.kbSleep, hl.dsp.exec_cmd(vars.sleepGestureCmd), locked)


---------------
---- Sound ----
---------------

create_bind({ vars.kbVolumeMute, "XF86AudioMute" }, hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), locked)
create_bind("XF86AudioMicMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), locked)

-- Volume keys, with the sound theme's volume tick after each step
-- (event-sound comes from home/main-user/sounds), so it plays at the new
-- volume. The touchpad twist in conf/gestures.lua stays silent: it steps
-- too often for a tick.
local function volume(change)
    return hl.dsp.exec_cmd(
        "wpctl set-mute @DEFAULT_AUDIO_SINK@ 0; wpctl set-volume -l " .. (vars.volumeMax / 100) ..
        " @DEFAULT_AUDIO_SINK@ " .. vars.volumeStep .. "%" .. change .. "; event-sound audio-volume-change"
    )
end
create_bind("XF86AudioRaiseVolume", volume("+"), locked_repeating)
create_bind("XF86AudioLowerVolume", volume("-"), locked_repeating)

-- The blue-light filter (home/main-user/night-light.nix) off, or back on
create_bind(vars.kbNightLight, hl.dsp.exec_cmd(
    "if systemctl --user -q is-active gammastep; then systemctl --user stop gammastep; "
    .. "crit-shell ipc call toast post 'Night light' 'Off until switched back on' wb_sunny info; "
    .. "else systemctl --user start gammastep; "
    .. "crit-shell ipc call toast post 'Night light' 'Following the sun' nightlight ok; fi"
))


--------------------
---- Mode layer ----
--------------------
-- A layer that locks on (vars.kbModeLayer): while it is, these keys act
-- without Super and every other key types as usual. The same key or Escape
-- lets go. The shell's bar lights a lamp with the layer's name meanwhile.
--   arrows / H J K L      focus that way      + SHIFT  move the window
--                                             + CTRL   resize it
--   1-0                   workspace           + SHIFT  take the window there
--   Page_Up / Page_Down   previous / next workspace
--   F fullscreen, M maximise, Space float, C centre, Q close

if #keys(vars.kbModeLayer) > 0 then
    local layer = vars.modeLayerName or "MODE"
    local leave = hl.dsp.submap("reset")

    hl.define_submap(layer, function()
        create_bind({ vars.kbModeLayer, "Escape" }, leave)

        local ways = {
            left  = { "Left", "H", -10, 0 },
            down  = { "Down", "J", 0, 10 },
            up    = { "Up", "K", 0, -10 },
            right = { "Right", "L", 10, 0 },
        }
        for dir, way in pairs(ways) do
            for i = 1, 2 do
                create_bind(way[i], hl.dsp.focus({ direction = dir }), repeating)
                create_bind("SHIFT + " .. way[i], hl.dsp.window.move({ direction = dir }))
                create_bind("CTRL + " .. way[i], fn.resize_active_window(way[3], way[4]), repeating)
            end
        end

        for i = 1, 10 do
            create_bind(tostring(i % 10), fn.wsaction("focus", "", i))
            create_bind("SHIFT + " .. (i % 10), fn.wsaction("move", "", i))
        end
        create_bind("Page_Up", hl.dsp.focus({ workspace = "-1" }), repeating)
        create_bind("Page_Down", hl.dsp.focus({ workspace = "+1" }), repeating)

        create_bind("F", hl.dsp.window.fullscreen({ mode = "fullscreen" }))
        create_bind("M", hl.dsp.window.fullscreen({ mode = "maximized" }))
        create_bind("Space", fn.toggle_float)
        create_bind("C", hl.dsp.window.center())
        create_bind("Q", crit.close and function() crit.close() end or hl.dsp.window.close())
    end)

    create_bind(vars.kbModeLayer, hl.dsp.submap(layer))
end


-----------------
---- Testing ----
-----------------

create_bind(
    "SUPER + ALT + F12",
    hl.dsp.exec_cmd(
        "notify-send -u low -i dialog-information-symbolic 'Test notification' " ..
        [["Here's a really long message to test truncation and wrapping\nYou can middle click or flick this notification to dismiss it!"]] ..
        " -a 'Shell' -A 'Test1=I got it!' -A 'Test2=Another action'"
    )
)
