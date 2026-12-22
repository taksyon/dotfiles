-- nix/home/main-user/programs/hyprland/conf/lib.lua
-- Helpers for the binds and rules: numbered workspace actions, resizing by
-- screen size, picture-in-picture placement, and the special workspace
-- toggles. From Caelestia's hypr/utils/functions.lua; the toggles' apps now
-- come from vars.specialApps instead of the Caelestia CLI's cli.json.

local vars = require("conf.vars")

local M = {}

-- Workspace i of the current group of ten (or of group i, range "group"):
-- focus it, or move the active window there (and follow, or not)
function M.wsaction(action, range, i)
    return function()
        local activews = hl.get_active_workspace()
        if not activews then return end

        local id = activews.id
        if type(id) ~= "number" or id < 1 then
            -- Named workspaces have no numbered group, fall back to the first one.
            id = 1
        end

        local slot = (id - 1) % 10 + 1
        local z    = range == "group" and ((i - 1) * 10 + slot) or (math.floor((id - 1) / 10) * 10 + i)

        if action == "move" then
            return hl.dispatch(hl.dsp.window.move({ workspace = z }))
        elseif action == "move_silent" then
            return hl.dispatch(hl.dsp.window.move({ workspace = z, follow = false }))
        else
            return hl.dispatch(hl.dsp.focus({ workspace = z }))
        end
    end
end

-- A size in percent of the screen (x, y; 0 keeps that side whole), for
-- hl.dsp.window.resize
function M.resize_by_screen(x, y, screen)
    screen = screen or hl.get_active_monitor()
    local size = screen and screen.mode

    if size and type(size.width) == "number" and type(size.height) == "number" then
        if not (x == 0 and y == 0) then
            local w = (x and x > 0) and math.floor(size.width * x / 100) or math.floor(size.width)
            local h = (y and y > 0) and math.floor(size.height * y / 100) or math.floor(size.height)
            return { x = w, y = h, relative = false }
        end
    end
end

-- Grow or shrink the active window by a percentage of its own size
function M.resize_active_window(x, y)
    return function() -- a function, so it reads the window at the time of the press
        local win = hl.get_active_window()
        if win and win.size then
            local w = (win.size.x * (x / 100)) or 800
            local h = (win.size.y * (y / 100)) or 600

            hl.dispatch(hl.dsp.window.resize({ x = w, y = h, relative = true }))
        else
            hl.dispatch(hl.dsp.no_op())
        end
    end
end

-- If `window` passes val_fn: run `actions`, then size it to a percentage of
-- its screen
function M.resizer(window, val_fn, x_percent, y_percent, actions)
    if window and val_fn(window) then
        local disp = (type(actions) == "table") and actions or { actions }
        for _, x in ipairs(disp) do
            hl.dispatch(x)
        end

        -- Target the matched window explicitly. Without window=, resize/set_prop
        -- act on the currently focused window instead, mangling whatever tiled
        -- window happened to be focused when this matched.
        local sz = M.resize_by_screen(x_percent, y_percent, window.monitor)
        if sz then
            sz.window = window
            hl.dispatch(hl.dsp.window.resize(sz))
        end
    end
end

-- Toggle floating on the active window. A window taken off the tiles comes
-- out at a quarter of the screen's area (half its width, half its height),
-- centred on its screen; one going back onto the tiles toggles plainly.
function M.toggle_float()
    local a = hl.get_active_window()
    if not a then return end
    -- Read before the toggle: the handle is live, so a.floating read
    -- afterwards is already the new state.
    local was_floating = a.floating
    hl.dispatch(hl.dsp.window.float({ window = a }))
    if was_floating then return end
    local mon = a.monitor or hl.get_active_monitor()
    local mode = mon and mon.mode
    if not (mode and type(mode.width) == "number" and type(mode.height) == "number") then return end
    -- mode is already in layout pixels (the monitor's scale applied)
    hl.dispatch(hl.dsp.window.resize({
        x = math.floor(mode.width / 2),
        y = math.floor(mode.height / 2),
        relative = false,
        window = a,
    }))
    hl.dispatch(hl.dsp.window.center({ window = a }))
end

-- Picture-in-picture: a quarter of the screen's height, in its bottom
-- right corner, keeping its shape
function M.move_actions(win)
    local screen = win and win.monitor or hl.get_active_monitor()
    local size = screen and screen.mode

    if size and win and win.size then
        local monitor_height = size.height
        local monitor_width  = size.width

        local scale_factor   = (monitor_height / 4) / win.size.y

        local target_width   = win.size.x * scale_factor
        local target_height  = win.size.y * scale_factor

        local x_resize       = math.floor(math.max(200, target_width))
        local y_resize       = math.floor(math.max(150, target_height))

        local offset         = math.min(monitor_width, monitor_height) * 0.03

        local move_x         = math.floor(screen.x + monitor_width - x_resize - offset)
        local move_y         = math.floor(screen.y + monitor_height - y_resize - offset)

        return {
            hl.dsp.window.resize({ x = x_resize, y = y_resize, window = win }),
            hl.dsp.window.move({ x = move_x, y = move_y, relative = false, window = win }),
            hl.dsp.window.set_prop({ prop = "keep_aspect_ratio", value = "true", window = win })
        }
    end
end

---------------------------------------------------------------------------
-- Special workspace toggles
---------------------------------------------------------------------------

-- A window field by name, trying snake_case for a camelCase key
local function get_field(obj, key)
    local value = obj[key]
    if value == nil and type(key) == "string" then
        value = obj[(key:gsub("(%u)", "_%1")):lower()]
    end
    return value
end

-- Every expected field found in actual (strings: contained in it)
local function deep_match(actual, expected)
    if type(expected) == "table" then
        if type(actual) ~= "table" and type(actual) ~= "userdata" then
            return false
        end
        for key, sub_expected in pairs(expected) do
            if not deep_match(get_field(actual, key), sub_expected) then
                return false
            end
        end
        return true
    else
        return actual and string.find(tostring(actual), tostring(expected), 1, true)
    end
end

-- The windows one app's match rules pick out, and whether each is already
-- on the special workspace
local function get_clients(clients, app, target_special)
    local matched = {}
    for _, window in ipairs(clients) do
        for _, rule in ipairs(app.match or {}) do
            if deep_match(window, rule) then
                local ws = window.workspace and window.workspace.name
                matched[#matched + 1] = { window = window, is_in_place = ws == "special:" .. target_special }
                break
            end
        end
    end
    return #matched > 0, matched
end

local function shell_join(argv)
    local quoted = {}
    for i, arg in ipairs(argv) do
        quoted[i] = "'" .. tostring(arg):gsub("'", [['"'"']]) .. "'"
    end
    return table.concat(quoted, " ")
end

-- Start what isn't running on the special workspace; fetch the strays
local function place_apps(apps, special)
    local target = "special:" .. special
    local clients = hl.get_windows() or {}

    for _, app in pairs(apps) do
        if app.enable ~= false then
            local running, found = get_clients(clients, app, special)
            if not running then
                if app.command then
                    hl.dispatch(hl.dsp.exec_cmd(shell_join(app.command), { workspace = target }))
                end
            elseif app.move then
                for _, c in ipairs(found) do
                    if not c.is_in_place then
                        hl.dispatch(hl.dsp.window.move({ window = c.window, workspace = target, follow = false }))
                    end
                end
            end
        end
    end
end

-- Open or hide a special workspace (with its apps). "specialws" is the
-- scratchpad key: it hides whichever special workspace is open
-- (vars.specialWsCloseAny), or toggles "special".
function M.toggle(special)
    return function()
        local active = hl.get_active_special_workspace()

        if special == "specialws" then
            local close_any = vars.specialWsCloseAny == nil or vars.specialWsCloseAny
            local target = close_any and active and active.name:gsub("^special:", "") or "special"
            return hl.dispatch(hl.dsp.workspace.toggle_special(target))
        end

        local here = active and active.name == "special:" .. special

        if not here then
            hl.dispatch(hl.dsp.focus({ workspace = "special:" .. special }))
        end

        local apps = (vars.specialApps or {})[special]
        if apps then
            place_apps(apps, special)
        end

        if here then
            hl.dispatch(hl.dsp.workspace.toggle_special(special))
        end
    end
end

-- Where screens go once one of them has changed size (the screen-scale
-- keys): `screens` is a list of { name, x, y, w, h } in logical pixels as
-- they lie now, `sizes` maps a name to its new { w, h }. Screens that
-- touch stay touching on the same side, and each is centred on the edge it
-- shares, so the stretch the pointer can cross is the whole side of the
-- smaller one. The largest screen stays where it is and the rest are laid
-- out from it. Returns name -> { x, y }; a screen touching nothing keeps
-- its place.
function M.arrange_screens(screens, sizes)
    local size, by_name, anchor = {}, {}, nil
    for _, s in ipairs(screens) do
        size[s.name] = sizes[s.name] or { w = s.w, h = s.h }
        by_name[s.name] = s
        local area = size[s.name].w * size[s.name].h
        if not anchor or area > size[anchor].w * size[anchor].h then anchor = s.name end
    end
    if not anchor then return {} end

    local function overlap(a0, a1, b0, b1) return math.min(a1, b1) - math.max(a0, b0) > 0 end
    -- the side of `a` that `b` lies against, as they are now
    local function side(a, b)
        if math.abs(a.x + a.w - b.x) <= 2 and overlap(a.y, a.y + a.h, b.y, b.y + b.h) then return "right" end
        if math.abs(b.x + b.w - a.x) <= 2 and overlap(a.y, a.y + a.h, b.y, b.y + b.h) then return "left" end
        if math.abs(a.y + a.h - b.y) <= 2 and overlap(a.x, a.x + a.w, b.x, b.x + b.w) then return "below" end
        if math.abs(b.y + b.h - a.y) <= 2 and overlap(a.x, a.x + a.w, b.x, b.x + b.w) then return "above" end
    end

    local at = { [anchor] = { x = by_name[anchor].x, y = by_name[anchor].y } }
    local queue = { anchor }
    while #queue > 0 do
        local a = table.remove(queue, 1)
        local sa, pa = size[a], at[a]
        for _, s in ipairs(screens) do
            local b = s.name
            local where = not at[b] and side(by_name[a], s)
            if where then
                local sb = size[b]
                local centre_x = pa.x + math.floor((sa.w - sb.w) / 2 + 0.5)
                local centre_y = pa.y + math.floor((sa.h - sb.h) / 2 + 0.5)
                if where == "right" then at[b] = { x = pa.x + sa.w, y = centre_y }
                elseif where == "left" then at[b] = { x = pa.x - sb.w, y = centre_y }
                elseif where == "below" then at[b] = { x = centre_x, y = pa.y + sa.h }
                else at[b] = { x = centre_x, y = pa.y - sb.h } end
                queue[#queue + 1] = b
            end
        end
    end
    for _, s in ipairs(screens) do
        at[s.name] = at[s.name] or { x = s.x, y = s.y }
    end
    return at
end

return M
