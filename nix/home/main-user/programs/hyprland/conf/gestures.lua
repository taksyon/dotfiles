-- nix/home/main-user/programs/hyprland/conf/gestures.lua
-- conf/gestures.lua  —  touchpad gesture set for Hyprland 0.55+ (Lua config),
-- and the touchscreen's (section 4)
-- Loaded from hyprland.lua with require("conf.gestures")
--
-- External tools used: wpctl (WirePlumber), brightnessctl, playerctl, grim, slurp, wl-copy (wl-clipboard)

local vars = require("conf.vars")

---------------------------------------------------------------------------
-- Helpers
---------------------------------------------------------------------------
local function clamp(x, lo, hi) return math.max(lo, math.min(hi, x)) end

-- Live gestures fire `update` many times per second. Spawning a process on every
-- event would be laggy, so this collects the tiny deltas and only calls
-- on_step(+1 / -1) each time they add up to one whole `step`.
local function live_steps(get_amount, step, on_step)
    local acc = 0
    local function feed(e)
        acc = acc + (get_amount(e) or 0)
        while math.abs(acc) >= step do
            local dir = acc > 0 and 1 or -1
            on_step(dir)
            acc = acc - dir * step
        end
    end
    return {
        start  = function(e)
            acc = 0; feed(e)
        end,
        update = feed,
        finish = function() acc = 0 end,
    }
end

local function sh(cmd) hl.exec_cmd(cmd) end

-- Scratchpad (special workspace) animations. With "bottom" (the default) a
-- special workspace rises up from the bottom when opened and keeps going out
-- through the top when closed; "top" flips both, so it drops in from the top
-- and leaves through the bottom. The arg pins the direction for both In and
-- Out (Hyprland's WorkspaceAnimationController).
local function special_anim(from)
    hl.animation({
        leaf    = "specialWorkspaceIn",
        enabled = true,
        speed   = 4,
        bezier  = "emphasizedDecel",
        style   = "slidevert " .. from,
    })
    hl.animation({
        leaf    = "specialWorkspaceOut",
        enabled = true,
        speed   = 3,
        bezier  = "emphasizedAccel",
        style   = "slidevert " .. from,
    })
end
special_anim("bottom")

---------------------------------------------------------------------------
-- Gesture tuning
---------------------------------------------------------------------------
hl.config({
    ["gestures.workspace_swipe_forever"]      = true, -- long swipe flies past several workspaces
    ["gestures.workspace_swipe_cancel_ratio"] = 0.3,  -- commit after 30% of the distance
    ["gestures.workspace_swipe_create_new"]   = true, -- swipe past the last one = new workspace
})

---------------------------------------------------------------------------
-- 1. Built-in 1:1 actions (these animate with your fingers)
---------------------------------------------------------------------------

-- 3-finger swipe left/right: switch workspace, following the fingers. (With
-- a special workspace open, set_special_swipe below swaps it for walking
-- the special workspaces, and back once it's closed.)
hl.gesture({ fingers = vars.workspaceSwipeFingers, direction = "horizontal", action = "workspace" })

-- 3-finger swipe up: toggle the "special" scratchpad, one-shot on release.
-- Not the live `action = "special"` gesture: while tracking your fingers,
-- that one plays the *open* animation in reverse (so with the "slidevert
-- bottom" style below it dragged the workspace down before closing up
-- through the top). A plain function fires on release and lets
-- specialWorkspaceIn/Out play their own directions.
-- If any special workspace is open (e.g. sysmon after swiping sideways),
-- close *that* one; toggling "special" by name would switch to it instead.
local function toggle_special()
    local active = hl.get_active_special_workspace()
    local target = active and (active.name:gsub("^special:", "")) or "special"
    hl.dispatch(hl.dsp.workspace.toggle_special(target))
end
hl.gesture({ fingers = 3, direction = "up", action = toggle_special })

-- A way out of a special workspace: a left click on the desktop behind it
-- (the gaps round its windows, or anywhere on an empty one) puts it away.
-- The click itself still goes where it was going (non_consuming). Not on
-- the screen's reserved edges, which are the shell's bar and frame, and
-- not over any window of the special workspace, floating ones included.
local function special_click_out()
    local special = hl.get_active_special_workspace()
    if not special then return end
    local mon = hl.get_monitor_at_cursor()
    local pos = hl.get_cursor_pos()
    if not mon or not pos then return end
    local scale = mon.scale or 1
    local w, h = mon.width / scale, mon.height / scale
    if mon.transform and mon.transform % 2 == 1 then w, h = h, w end
    local r = mon.reserved or {}
    local x, y = pos.x - mon.x, pos.y - mon.y
    if x < (r.left or 0) or y < (r.top or 0) or x >= w - (r.right or 0) or y >= h - (r.bottom or 0) then
        return
    end
    for _, win in ipairs(hl.get_windows() or {}) do
        local ws = win.workspace and win.workspace.name
        if ws == special.name and win.mapped ~= false and win.at and win.size
            and pos.x >= win.at.x and pos.x < win.at.x + win.size.x
            and pos.y >= win.at.y and pos.y < win.at.y + win.size.y then
            return
        end
    end
    hl.dispatch(hl.dsp.workspace.toggle_special((special.name:gsub("^special:", ""))))
end
hl.bind("mouse:272", special_click_out, { non_consuming = true })

-- 3-finger swipe left/right *while a special workspace is open*: cycle
-- through the other special workspaces instead of the normal ones underneath.
-- 3-finger horizontal is the live "workspace" swipe (top of this file), and a
-- built-in gesture can't be conditional, so swap the binding whenever a
-- special workspace opens or closes. Swipe left = next (down the bar's
-- list), right = previous (up).
-- The ring: the special workspaces with windows, and one empty extra. The
-- extra is the open special workspace while it's empty; leave it empty and
-- it's forgotten. With no empty one open, a spare joins instead: the first
-- free name of s1, s2, ..., so swiping onto it opens a new special
-- workspace (the bar draws the spare as a grey +).
-- Order: special_order, then other names alphabetically, then s1, s2, ...
-- The ring is written to ring_file (a name and its last-open stamp per line,
-- the spare as +name): criticality-shell's bar draws its special cells from
-- it, and a config reload reads it back so nothing's forgotten.
local special_order = { "special", "sysmon", "explorer" }
local ring_file = (os.getenv("XDG_RUNTIME_DIR") or "/tmp") .. "/criticality-special-ring"

local function special_rank(name)
    for i, n in ipairs(special_order) do
        if n == name then return i - 1 end
    end
    local n = name:match("^s(%d+)$")
    return n and 1000 + tonumber(n) or 500
end

local function strip_special(name)
    return (name:gsub("^special:", ""))
end

-- name -> stamp of when it was last open (0: not since it was remembered)
local known, stamp = {}, 0
do
    local f = io.open(ring_file, "r")
    if f then
        for line in f:lines() do
            local name, st = line:match("^([^%s+][^%s]*)%s*(%d*)")
            if name then
                known[name] = tonumber(st) or 0
                stamp = math.max(stamp, known[name])
            end
        end
        f:close()
    end
end

local function special_ring()
    local active = hl.get_active_special_workspace()
    local current = active and strip_special(active.name)
    local busy, exists = {}, {}
    for _, ws in ipairs(hl.get_workspaces() or {}) do
        if ws.special then
            local name = strip_special(ws.name)
            exists[name] = true
            known[name] = known[name] or 0
            if (ws.windows or 0) > 0 then busy[name] = true end
        end
    end
    if current then known[current] = known[current] or 0 end

    -- the one empty workspace kept: the open one, only while it's open
    local keep
    if current and not busy[current] then
        keep = current
    end
    for name in pairs(known) do
        if not busy[name] and name ~= keep then known[name] = nil end
    end

    local names, spare = {}, nil
    for name in pairs(known) do names[#names + 1] = name end
    if not keep then
        local n = 1
        while known["s" .. n] or exists["s" .. n] do n = n + 1 end
        spare = "s" .. n
        names[#names + 1] = spare
    end
    table.sort(names, function(a, b)
        local ra, rb = special_rank(a), special_rank(b)
        if ra ~= rb then return ra < rb end
        return a < b
    end)
    return names, current, spare
end

local last_published
local function publish_ring()
    local names, _, spare = special_ring()
    local lines = {}
    for _, n in ipairs(names) do
        lines[#lines + 1] = n == spare and ("+" .. n) or (n .. " " .. known[n])
    end
    local text = table.concat(lines, "\n") .. "\n"
    if text == last_published then return end
    local f = io.open(ring_file, "w")
    if not f then return end
    f:write(text)
    f:close()
    last_published = text
end

-- after the event has settled (a closing window still counts during
-- window.close), and once for a burst of events
local publish_pending = false
local function schedule_publish()
    if publish_pending then return end
    publish_pending = true
    hl.timer(function()
        publish_pending = false
        publish_ring()
    end, { timeout = 60, type = "oneshot" })
end
for _, event in ipairs({ "workspace.created", "workspace.removed", "window.open", "window.close",
    "window.destroy", "window.move_to_workspace" }) do
    hl.on(event, schedule_publish)
end

-- Closing a special workspace's last window leaves it open (empty) instead
-- of closing it, so you can open something else there.
hl.config({ ["misc.close_special_on_empty"] = false })

local function cycle_special(step)
    local names, current = special_ring()
    if not current or #names < 2 then return end
    local idx = 1
    for i, n in ipairs(names) do
        if n == current then idx = i end
    end
    local target = names[(idx - 1 + step) % #names + 1]
    -- Swipe left (next, one down the bar's list) keeps the default: the open
    -- workspace leaves through the top and the next one rises from the
    -- bottom. Swipe right (previous, one up) flips it for this one switch:
    -- out through the bottom, in from the top. The style is read when the
    -- animation starts, so switch back right away.
    if step < 0 then special_anim("top") end
    hl.dispatch(hl.dsp.workspace.toggle_special(target))
    if step < 0 then special_anim("bottom") end
end

-- What a plain swipe does depends on what is in front of you.
-- 3 fingers:
--   "normal"   left/right the live workspace swipe, up the scratchpad, down
--              a region screenshot (registered as this file loads)
--   "special"  a special workspace is open: left/right walk the specials
-- 4 fingers:
--   "normal"   left/right carry the window a workspace over, up the fuel map
--   "float"    the active window floats: a swipe any way drags it about
--              (the built-in "move", as SUPER + 3 fingers does for any
--              window). Carrying and the fuel map are a tiled window or the
--              desktop away (or their keys); the 3-finger swipes stay.
-- A built-in gesture can't be conditional, so the bindings are swapped when
-- the state changes. swipe_bindings and carry_bindings are filled in further
-- down, once every action they name exists; until then the bindings are the
-- file's own.
local swipe_mode, special_open = "normal", false
local carry_mode = "normal"
local swipe_bindings, carry_bindings = nil, nil
local function swap_swipes(fingers, sets, from, to)
    for _, b in ipairs(sets[from]) do
        hl.gesture({ fingers = fingers, direction = b[1], action = "unset" })
    end
    for _, b in ipairs(sets[to]) do
        hl.gesture({ fingers = fingers, direction = b[1], action = b[2] })
    end
end
local function refresh_swipes()
    if swipe_bindings then
        local mode = special_open and "special" or "normal"
        if mode ~= swipe_mode then
            swap_swipes(3, swipe_bindings, swipe_mode, mode)
            swipe_mode = mode
        end
    end
    if carry_bindings then
        local win = hl.get_active_window()
        local mode = (win and win.floating and win.mapped ~= false) and "float" or "normal"
        if mode ~= carry_mode then
            swap_swipes(4, carry_bindings, carry_mode, mode)
            carry_mode = mode
        end
    end
end
local function set_special_swipe(on)
    special_open = on
    refresh_swipes()
end

hl.on("workspace.special_active", function(ws)
    set_special_swipe(ws ~= nil and ws.special == true)
    if ws ~= nil and ws.special == true then
        stamp = stamp + 1
        known[strip_special(ws.name)] = stamp
    end
    schedule_publish()
end)
-- A config reload registers the plain workspace swipe again; re-apply the
-- special one if a special workspace is open.
set_special_swipe(hl.get_active_special_workspace() ~= nil)
publish_ring()

-- Pinch directions: Hyprland names them after *zooming*, not finger motion:
--   fingers together → "pinchout" (alias "zoomout")
--   fingers apart    → "pinchin"  (alias "zoomin")
-- so this file uses the zoom aliases to keep that readable.

-- 3-finger pinch, fingers together: toggle fullscreen.
-- Not Hyprland's own "fullscreen" action: that one switches the window over
-- the moment the fingers land (the app redraws at its new size at once) and
-- then drags the border after the fingers, so the content jumps long before
-- its frame arrives. Here nothing moves until the pinch is clearly meant
-- (fingers 15% closer); then it toggles once and the ordinary animation
-- carries content and border together.
local fs_s0, fs_done
hl.gesture({
    fingers = 3,
    direction = "zoomout",
    action = {
        start = function(e)
            fs_s0, fs_done = e and e.scale or 1, false
        end,
        update = function(e)
            if fs_done or not e or not e.scale then return end
            if e.scale <= (fs_s0 or 1) * 0.85 then
                fs_done = true
                hl.dispatch(hl.dsp.window.fullscreen({ mode = "fullscreen" }))
            end
        end,
    }
})

-- 4-finger pinch, fingers together: close the window
hl.gesture({ fingers = 4, direction = "zoomout", action = "close" })

-- 4-finger spread, fingers apart: criticality-shell's tool rack (screenshot,
-- text grab, colour pick, emoji, clipboard, cheatsheet); again to put it away
hl.gesture({
    fingers = 4,
    direction = "zoomin",
    action = function()
        sh("crit-shell ipc call tools toggle")
    end
})

-- SUPER + 3-finger swipe: drag the active window around, no clicking
hl.gesture({ fingers = 3, direction = "swipe", mods = "SUPER", action = "move" })

-- SUPER + ALT + 3-finger swipe: resize the active window
hl.gesture({
    fingers = 3,
    direction = "swipe",
    mods = "SUPER ALT",
    action =
    "resize"
})

-- ALT + 3-finger swipe up: toggle floating
hl.gesture({ fingers = 3, direction = "up", mods = "ALT", action = "float" })

-- SUPER + 2-finger pinch: live magnifier anchored at the cursor
-- (mod-gated so normal pinch-to-zoom in browsers/PDF viewers still works)
hl.gesture({
    fingers = 2,
    direction = "pinch",
    mods = "SUPER",
    action = "cursor_zoom",
    zoom_level = 1,
    mode = "live"
})

---------------------------------------------------------------------------
-- 2. One-shot Lua actions
---------------------------------------------------------------------------
-- 4-finger swipe left/right: carry the active window to the next/previous
-- workspace and follow it (matches the default "natural" swipe direction)
local function carry_window(step)
    return function()
        hl.dispatch(hl.dsp.window.move({ workspace = step, follow = true }))
    end
end
local carry_next, carry_prev = carry_window("r+1"), carry_window("r-1")
hl.gesture({ fingers = 4, direction = "left", action = carry_next })
hl.gesture({ fingers = 4, direction = "right", action = carry_prev })

-- 3-finger swipe down: region screenshot straight to the clipboard, nothing
-- saved. criticality-shell's frozen shutter when it's running, else grim+slurp.
local function region_screenshot()
    sh([[crit-shell ipc call screenshot clip || grim -g "$(slurp)" - | wl-copy]])
end
hl.gesture({ fingers = 3, direction = "down", action = region_screenshot })

-- The two sets of plain 3-finger swipes (see refresh_swipes above; the
-- 4-finger sets follow the fuel map below), and the events that can change
-- which one is wanted: another window in front, or the one in front put to
-- float or tile.
swipe_bindings = {
    normal = {
        { "horizontal", "workspace" },
        { "up",         toggle_special },
        { "down",       region_screenshot },
    },
    special = {
        { "left",  function() cycle_special(1) end },
        { "right", function() cycle_special(-1) end },
        { "up",    toggle_special },
        { "down",  region_screenshot },
    },
}
-- (after the event has settled: the window list still has the old state
-- inside the handler)
local swipes_pending = false
local function schedule_swipes()
    if swipes_pending then return end
    swipes_pending = true
    hl.timer(function()
        swipes_pending = false
        refresh_swipes()
    end, { timeout = 30, type = "oneshot" })
end
for _, event in ipairs({ "window.active", "window.update_rules", "window.update_state", "window.open",
    "window.close", "window.move_to_workspace", "workspace.active" }) do
    hl.on(event, schedule_swipes)
end
refresh_swipes()

---------------------------------------------------------------------------
-- 3. Live Lua gestures (react continuously while your fingers move)
---------------------------------------------------------------------------
-- 3-finger spread, then either:
--   TWIST: volume knob. Clockwise = louder. Capped at vars.volumeMax (150%),
--          same as the volume keys and the shell's sliders.
--   SLIDE: skip the track. Right = next, left = previous; once per gesture.
-- (fingers-apart only, so 3-finger fingers-together stays free for fullscreen;
-- start with a slight spread so it registers, then twist or slide.)
-- Whichever moves first claims the gesture: a twist step locks out the skip,
-- and once the fingers are sliding, twist is ignored, so neither sets off
-- the other. A pinch event's delta is the fingers' centre moving (libinput,
-- not affected by natural scrolling), its rotation the twist since the last.
local knob_step, slide_lock, slide_skip = 6, 60, 160 -- degrees, px, px
local knob_rot, slide_x, spread_mode = 0, 0, nil      -- mode: nil, "knob", "done"
local function spread_feed(e)
    if spread_mode == "done" then return end
    slide_x = slide_x + ((e.delta and e.delta.x) or 0)
    if spread_mode ~= "knob" and math.abs(slide_x) >= slide_lock then
        knob_rot = 0 -- sliding: a twist now is just the hand turning
        if math.abs(slide_x) >= slide_skip then
            sh("playerctl " .. (slide_x > 0 and "next" or "previous"))
            spread_mode = "done"
        end
        return
    end
    knob_rot = knob_rot + (e.rotation or 0)
    while math.abs(knob_rot) >= knob_step do
        local dir = knob_rot > 0 and 1 or -1
        spread_mode = "knob"
        sh("wpctl set-volume -l " .. (vars.volumeMax / 100) .. " @DEFAULT_AUDIO_SINK@ 2%" ..
            (dir > 0 and "+" or "-"))
        knob_rot = knob_rot - dir * knob_step
    end
end
hl.gesture({
    fingers = 3,
    direction = "zoomin",
    action = {
        -- start gets the same event as the first update, so only reset here
        start  = function() knob_rot, slide_x, spread_mode = 0, 0, nil end,
        update = spread_feed,
        finish = function() spread_mode = nil end,
    }
})

-- 4-finger swipe up: criticality-shell's fuel map, the line of workspaces,
-- drawn out of the screen as the fingers go up (and back in as they come
-- down). Carry on sideways (the gesture is still the same one) to run along
-- the line, and let go to zoom into the workspace picked, or with the
-- fingers brought back down, into the one you were on. The shell reads the
-- swipe from fuelmap_file: "<id> live <x> <y>" while the fingers are down
-- and "<id> done <x> <y>" when they lift, x and y the travel since they
-- landed (left and up negative). It turns them into workspaces and zoom
-- itself (fuelmap.swipeDistance and riseDistance in shell.json).
local fuelmap_file = (os.getenv("XDG_RUNTIME_DIR") or "/tmp") .. "/criticality-fuelmap"
local fuelmap_x, fuelmap_y, fuelmap_sx, fuelmap_sy, fuelmap_id, fuelmap_n = 0, 0, nil, nil, "", 0
local function fuelmap_write(state)
    local x, y = math.floor(fuelmap_x + 0.5), math.floor(fuelmap_y + 0.5)
    -- the rise (y) drives the zoom: every unit counts; sideways skips jitter
    if state == "live" and fuelmap_sx and math.abs(x - fuelmap_sx) < 3 and math.abs(y - fuelmap_sy) < 1 then
        return
    end
    local f = io.open(fuelmap_file, "w")
    if not f then return end
    f:write(fuelmap_id .. " " .. state .. " " .. x .. " " .. y .. "\n")
    f:close()
    fuelmap_sx, fuelmap_sy = x, y
end
local fuelmap_swipe = {
    -- start gets the same event as the first update, so only reset here
    start  = function()
        fuelmap_n = fuelmap_n + 1
        fuelmap_id = os.time() .. "." .. fuelmap_n
        fuelmap_x, fuelmap_y, fuelmap_sx, fuelmap_sy = 0, 0, nil, nil
        fuelmap_write("live")
    end,
    update = function(e)
        fuelmap_x = fuelmap_x + ((e.delta and e.delta.x) or 0)
        fuelmap_y = fuelmap_y + ((e.delta and e.delta.y) or 0)
        fuelmap_write("live")
    end,
    finish = function() fuelmap_write("done") end,
}
hl.gesture({ fingers = 4, direction = "up", action = fuelmap_swipe })

-- The two sets of plain 4-finger swipes (see refresh_swipes above): with a
-- floating window in front a 4-finger swipe moves it.
carry_bindings = {
    normal = {
        { "left",  carry_next },
        { "right", carry_prev },
        { "up",    fuelmap_swipe },
    },
    float = {
        { "swipe", "move" },
    },
}
refresh_swipes()

-- SUPER + 4-finger slide up/down: screen brightness dimmer
hl.gesture({
    fingers = 4,
    direction = "vertical",
    mods = "SUPER",
    action = live_steps(
        function(e) return -e.delta.y end, 12, -- up is negative y, so flip it
        function(dir) sh("brightnessctl -q set 3%" .. (dir > 0 and "+" or "-")) end
    )
})

-- ALT + 3-finger slide left/right: scrub through whatever is playing
hl.gesture({
    fingers = 3,
    direction = "horizontal",
    mods = "ALT",
    action = live_steps(
        function(e) return e.delta.x end, 15,
        function(dir) sh("playerctl position 2" .. (dir > 0 and "+" or "-")) end
    )
})

-- SUPER + 3-finger pinch: "glass dial" — pinch fingers together to fade the
-- active window see-through, spread them to make it solid again (looks great
-- with blur on). No twist: it follows the distance between your fingers.
-- Sets the window's own opacity prop: the `opacity ... override` rule in
-- conf/rules.lua
-- makes every window ignore decoration.active_opacity.
-- Hyprland can't report a window's opacity back, so remember what we set.
local glass = {}         -- stable_id → opacity this dial last set
local glass_win, glass_base, glass_s0
hl.gesture({
    fingers = 3,
    direction = "pinch",
    mods = "SUPER",
    action = {
        start  = function(e)
            glass_win = hl.get_active_window()
            glass_base = glass_win and glass[glass_win.stable_id] or vars.windowOpacity
            glass_s0 = e and e.scale -- pinch scale starts at ~1.0, so measure from here
        end,
        update = function(e)
            if not glass_win or not e.scale then return end
            glass_s0 = glass_s0 or e.scale
            local v = clamp(glass_base + (e.scale - glass_s0) * 0.8, 0.2, 1.0)
            glass[glass_win.stable_id] = v
            hl.dispatch(hl.dsp.window.set_prop({
                prop = "opacity", value = string.format("%.2f override", v),
                window = "address:" .. glass_win.address,
            }))
        end,
    }
})
hl.on("window.close", function(win)
    if win then glass[win.stable_id] = nil end
end)

-- SUPER + 4-finger pinch: "breathing" gaps — pinch in for zen/no-gaps,
-- spread out to give your windows room
local base_in, base_out, gaps_s0
hl.gesture({
    fingers = 4,
    direction = "pinch",
    mods = "SUPER",
    action = {
        start = function(e)
            gaps_s0  = e and e.scale
            base_in  = hl.get_config("general.gaps_in").top
            base_out = hl.get_config("general.gaps_out").top
        end,
        update = function(e)
            hl.config({
                ["general.gaps_in"]  = math.floor(clamp(base_in + (e.scale - (gaps_s0 or 1)) * 20, 0,
                    30)),
                ["general.gaps_out"] = math.floor(clamp(base_out + (e.scale - (gaps_s0 or 1)) * 40,
                    0, 60)),
            })
        end,
    }
})

---------------------------------------------------------------------------
-- 4. Touchscreen
---------------------------------------------------------------------------
-- Hyprland has no gestures for touchscreens beyond a one-finger workspace
-- swipe, so on hosts with one (home/main-user/touchscreen) the
-- touch-gestures service watches the panel and calls touch_gesture() below
-- through `hyprctl eval`, once per gesture, when it's clear which one it is:
--   touch_gesture("swipe", fingers, "left" | "right" | "up" | "down")   3+ fingers
--   touch_gesture("pinch", fingers, "in" | "out")                       3+ fingers
-- Directions are as seen on screen, whichever way it's turned. The same set
-- as the touchpad's where there is one; nothing here follows the fingers.
-- One and two fingers are left to the apps (tap, scroll, pinch to zoom),
-- and one at the screen's edges to criticality-shell, whose frame takes a
-- tap or a stroke at a drawer's place there and brings that drawer out.
local function shell(call)
    return function() sh("crit-shell ipc call " .. call) end
end

-- left = next, right = previous, like the touchpad's swipe: the workspaces,
-- or the special workspaces while one is open
local function step_workspace(step)
    return function()
        if hl.get_active_special_workspace() then
            cycle_special(step)
        else
            hl.dispatch(hl.dsp.focus({ workspace = step > 0 and "r+1" or "r-1" }))
        end
    end
end

local touch = {
    ["swipe:3:left"]  = step_workspace(1),
    ["swipe:3:right"] = step_workspace(-1),
    ["swipe:3:up"]    = toggle_special,
    ["swipe:3:down"]  = region_screenshot,
    ["pinch:3:in"]    = function() hl.dispatch(hl.dsp.window.fullscreen({ mode = "fullscreen" })) end,
    ["swipe:4:left"]  = carry_window("r+1"),
    ["swipe:4:right"] = carry_window("r-1"),
    ["swipe:4:up"]    = shell("fuelmap open"),
    ["pinch:4:in"]    = function() hl.dispatch(hl.dsp.window.close()) end,
    ["pinch:4:out"]   = shell("tools toggle"),
}

-- A global, so `hyprctl eval` finds it.
function touch_gesture(kind, fingers, direction)
    local action = touch[kind .. ":" .. fingers .. ":" .. direction]
    if action then action() end
end

---------------------------------------------------------------------------
-- 5. Debug: uncomment to see the raw numbers your touchpad sends
--    (handy for tuning the step sizes and multipliers above)
---------------------------------------------------------------------------
-- hl.gesture({ fingers = 5, direction = "pinch", action = {
--     update = function(e)
--         hl.notification.create({ text = string.format("dx=%.1f dy=%.1f scale=%.2f rot=%.1f",
--             e.delta.x, e.delta.y, e.scale or 0, e.rotation or 0), timeout = 800, icon = 1 })
--     end,
-- } })

-- For cheatsheet.lua (require("conf.gestures") returns this): the special
-- workspace cycle order, so the cheatsheet shows it without its own copy.
return {
    special_order = special_order,
}
