-- ~/.config/caelestia/gestures.lua  —  touchpad gesture set for Hyprland 0.55+ (Lua config)
-- Symlinked by caelestia.nix; loaded from hypr-user.lua with require("gestures")
--
-- External tools used: wpctl (WirePlumber), brightnessctl, playerctl, grim, slurp, wl-copy (wl-clipboard)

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

-- 3-finger swipe up: toggle the "special" scratchpad, one-shot on release.
-- Replaces Caelestia's live `action = "special"` gesture: while tracking your
-- fingers, that one plays the *open* animation in reverse (so with the
-- "slidevert bottom" style in hypr-user.lua it dragged the workspace down
-- before closing up through the top). A plain function fires on release and
-- lets specialWorkspaceIn/Out play their own directions.
hl.gesture({ fingers = 3, direction = "up", action = "unset" })
-- If any special workspace is open (e.g. sysmon after swiping sideways),
-- close *that* one; toggling "special" by name would switch to it instead.
hl.gesture({
    fingers = 3,
    direction = "up",
    action = function()
        local active = hl.get_active_special_workspace()
        local target = active and (active.name:gsub("^special:", "")) or "special"
        hl.dispatch(hl.dsp.workspace.toggle_special(target))
    end
})

-- 3-finger swipe left/right *while a special workspace is open*: cycle
-- through the other special workspaces instead of the normal ones underneath.
-- Caelestia binds 3-finger horizontal to the live "workspace" swipe, and a
-- built-in gesture can't be conditional, so swap the binding whenever a
-- special workspace opens or closes. Swipe left = next, right = previous
-- (same feel as the normal "natural" workspace swipe).
-- Cycles through special workspaces that exist and have windows (plus the
-- one open now), with the "special" scratchpad first, then by name.
local function special_ring()
    local active = hl.get_active_special_workspace()
    local names = {}
    for _, ws in ipairs(hl.get_workspaces() or {}) do
        if ws.special and ((ws.windows or 0) > 0 or (active and ws.name == active.name)) then
            names[#names + 1] = (ws.name:gsub("^special:", ""))
        end
    end
    table.sort(names, function(a, b)
        if a == "special" or b == "special" then return a == "special" and b ~= "special" end
        return a < b
    end)
    return names, active and (active.name:gsub("^special:", ""))
end

local function cycle_special(step)
    local names, current = special_ring()
    if not current or #names < 2 then return end
    local idx = 1
    for i, n in ipairs(names) do
        if n == current then idx = i end
    end
    local target = names[(idx - 1 + step) % #names + 1]
    hl.dispatch(hl.dsp.workspace.toggle_special(target))
end

local special_swipe_mode = false
local function set_special_swipe(on)
    if on == special_swipe_mode then return end
    special_swipe_mode = on
    if on then
        hl.gesture({ fingers = 3, direction = "horizontal", action = "unset" })
        hl.gesture({ fingers = 3, direction = "left", action = function() cycle_special(1) end })
        hl.gesture({ fingers = 3, direction = "right", action = function() cycle_special(-1) end })
    else
        hl.gesture({ fingers = 3, direction = "left", action = "unset" })
        hl.gesture({ fingers = 3, direction = "right", action = "unset" })
        hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })
    end
end

hl.on("workspace.special_active", function(ws)
    set_special_swipe(ws ~= nil and ws.special == true)
end)
-- A config reload re-registers Caelestia's gestures; re-apply if one is open.
set_special_swipe(hl.get_active_special_workspace() ~= nil)

-- Pinch directions: Hyprland names them after *zooming*, not finger motion:
--   fingers together → "pinchout" (alias "zoomout")
--   fingers apart    → "pinchin"  (alias "zoomin")
-- so this file uses the zoom aliases to keep that readable.

-- 3-finger pinch, fingers together: toggle fullscreen
hl.gesture({ fingers = 3, direction = "zoomout", action = "fullscreen" })

-- 4-finger spread, fingers apart: close the window
hl.gesture({ fingers = 4, direction = "zoomin", action = "close" })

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
hl.gesture({
    fingers = 4,
    direction = "left",
    action = function()
        hl.dispatch(hl.dsp.window.move({ workspace = "r+1", follow = true }))
    end
})
hl.gesture({
    fingers = 4,
    direction = "right",
    action = function()
        hl.dispatch(hl.dsp.window.move({ workspace = "r-1", follow = true }))
    end
})

-- unset 3 down
hl.gesture({ fingers = 3, direction = "down", action = "unset" })
-- 3-finger swipe down: region screenshot straight to the clipboard
hl.gesture({
    fingers = 3,
    direction = "down",
    action = function()
        sh([[grim -g "$(slurp)" - | wl-copy]])
    end
})

---------------------------------------------------------------------------
-- 3. Live Lua gestures (react continuously while your fingers move)
---------------------------------------------------------------------------
-- 3-finger spread + TWIST: volume knob. Clockwise = louder. Capped at 100%.
-- (fingers-apart only, so 3-finger fingers-together stays free for fullscreen;
-- start the twist with a slight spread so it registers)
hl.gesture({
    fingers = 3,
    direction = "zoomin",
    action = live_steps(
        function(e) return e.rotation end, 6, -- every 6° of twist = one step
        function(dir)
            sh("wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 2%" ..
                (dir > 0 and "+" or "-"))
        end
    )
})

hl.gesture({ fingers = 4, direction = "down", action = "unset" })
-- 4-finger slide up/down: screen brightness dimmer
hl.gesture({
    fingers = 4,
    direction = "vertical",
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
-- Sets the window's own opacity prop: Caelestia's `opacity ... override`
-- window rule makes every window ignore decoration.active_opacity.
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
            glass_base = glass_win and glass[glass_win.stable_id] or require("variables").windowOpacity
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
-- 4. Super tap → launcher, but not after a SUPER + gesture
---------------------------------------------------------------------------
-- Caelestia opens the launcher when Super is released with no other key
-- pressed in between. Gestures aren't keys, so letting go of Super after a
-- SUPER gesture (move, resize, magnifier, dials…) opened the launcher too.
-- Built-in gestures (and mouse buttons/scroll) have no Lua hook, so go by
-- timing for those: only a quick tap of Super opens it.
-- Keys: Hyprland already skips this release bind when another key is
-- pressed while Super is held (SUPER + C). But typing fast, Super often
-- comes up a few ms *before* the other key goes down; Hyprland then sees a
-- clean tap and the bind fires (and the key arrives without Super, so the
-- SUPER + C bind can't run either). So the launcher waits SUPER_GRACE_MS
-- after the release, and any key pressed in that gap cancels it.
-- The key event fires before binds are handled, so all of this is known by
-- the time the release bind runs.
local SUPER_L_KEYCODE = 133 -- xkb keycode: evdev KEY_LEFTMETA (125) + 8
local SUPER_TAP_MS    = 400 -- hold Super longer than this and it's not a tap
local SUPER_GRACE_MS  = 150 -- a key within this long after release cancels the launcher
local super_down_ms, super_combo, super_tapped = nil, false, false
local launcher_pending = false
hl.on("input.keyboard.key", function(keycode, time_ms, state)
    if keycode ~= SUPER_L_KEYCODE then
        if state == 1 then
            -- another key while Super is held: a keybind, not a tap
            if super_down_ms ~= nil then super_combo = true end
            -- ...or right after it was let go: a keybind typed too fast
            launcher_pending = false
        end
        return
    end
    if state == 1 then -- pressed
        super_down_ms, super_combo = time_ms, false
        launcher_pending = false
    else
        super_tapped = super_down_ms ~= nil and not super_combo
            and (time_ms - super_down_ms) < SUPER_TAP_MS
        super_down_ms = nil
    end
end)

local launcher_key = "SUPER + SUPER_L" -- Caelestia's kbLauncher default
hl.unbind(launcher_key)
hl.bind(launcher_key, function()
    if not super_tapped then return end
    launcher_pending = true
    hl.timer(function()
        if launcher_pending then
            launcher_pending = false
            hl.dispatch(hl.dsp.global("caelestia:launcher"))
        end
    end, { timeout = SUPER_GRACE_MS, type = "oneshot" })
end, { release = true })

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
