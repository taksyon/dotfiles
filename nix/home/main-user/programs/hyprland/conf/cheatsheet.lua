-- nix/home/main-user/programs/hyprland/conf/cheatsheet.lua
-- conf/cheatsheet.lua  —  data for the keybind/gesture cheatsheet
-- Loaded from hyprland.lua with require("conf.cheatsheet").
--
-- On every config load this resolves the kb* variables (conf/vars.lua) to
-- their current keys and writes the list to $XDG_RUNTIME_DIR/hypr-cheatsheet.json,
-- which criticality-shell's OPERATING PROCEDURES card reads. Rebinding a key in
-- vars.lua updates the card on its own; adding a new bind or gesture means
-- adding a line here.
--
-- Key entries: { <kb* variable name, or a literal "MOD + Key" string, or a list of either>, "description" }
-- Gesture entries: { mods, fingers, motion, "description" }

local vars = require("conf.vars")

local function ws(var) return vars[var] .. " + 1-0" end
-- An app's name for its line: the shell's own one by the name the shell
-- gives it (vars.editor, vars.fileExplorer: "shell")
local function app_name(cmd, own) return cmd == "shell" and own or cmd end

local keybinds = {
    { "Workspaces", {
        { ws("kbGoToWs"),                            "Go to workspace 1–10" },
        { ws("kbMoveWinToWs"),                       "Move window to workspace 1–10" },
        { ws("kbMoveWinToWsSilent"),                 "Send window to workspace 1–10 (stay here)" },
        { ws("kbGoToWsGroup"),                       "Go to workspace group" },
        { ws("kbMoveWinToWsGroup"),                  "Move window to workspace group" },
        { "kbNextWs",                                "Next workspace" },
        { "kbPrevWs",                                "Previous workspace" },
        { "kbNextWsGroup",                           "Next workspace group" },
        { "kbPrevWsGroup",                           "Previous workspace group" },
        { "kbMoveWinToWsNext",                       "Move window to next workspace" },
        { "kbMoveWinToWsPrev",                       "Move window to previous workspace" },
    } },
    { "Special workspaces", {
        { "kbSpecialWs",                             "Toggle scratchpad" },
        { "kbMoveWinToWsSpecial",                    "Move window to scratchpad" },
        { "kbMoveWinFromWsSpecial",                  "Move window out of scratchpad" },
        { "kbSystemMonitorWs",                       "Toggle system monitor (btop)" },
        { "kbMusicWs",                               "Toggle music" },
        { "kbCommunicationWs",                       "Toggle communication" },
        { "kbTodoWs",                                "Toggle todo" },
    } },
    { "Windows", {
        { "SUPER + Arrows",                          "Focus window in direction" },
        { "SUPER + SHIFT + Arrows",                  "Swap window in direction" },
        { "kbCloseWindow",                           "Close window" },
        { "kbWindowFullscreen",                      "Fullscreen" },
        { "kbWindowBorderedFullscreen",              "Maximise (keep bar and gaps)" },
        { "kbToggleWindowFloating",                  "Toggle floating" },
        { "kbPinWindow",                             "Pin (show on every workspace)" },
        { "kbWindowPip",                             "Picture-in-picture (float, pin, corner)" },
        { "kbCenterWindow",                          "Centre window" },
        { "kbNormalizeWindow",                       "Reset size (55×70%) and centre" },
        { { vars.kbMoveWindow, "SUPER + mouse:272" }, "Drag to move window" },
        { { vars.kbResizeWindow, "SUPER + mouse:273" }, "Drag to resize window" },
        { "kbWindowIncreaseWidth",                   "Wider" },
        { "kbWindowDecreaseWidth",                   "Narrower" },
        { "kbWindowIncreaseHeight",                  "Taller" },
        { "kbWindowDecreaseHeight",                  "Shorter" },
        { "kbWindowCycleNext",                       "Window switcher (let go of Alt to go)" },
        { "kbWindowCyclePrev",                       "Window switcher, backwards" },
    } },
    { "Groups (tabs)", {
        { "kbToggleGroup",                           "Make window a group / ungroup all" },
        { "kbUngroup",                               "Take window out of group" },
        { "kbGroupLockActive",                       "Lock group" },
        { "kbWindowGroupCycleNext",                  "Next tab in group" },
        { "kbWindowGroupCyclePrev",                  "Previous tab in group" },
    } },
    { "Apps", {
        { "kbTerminal",                              "Terminal (" .. vars.terminal .. ")" },
        { "kbBrowser",                               "Browser (" .. vars.browser .. ")" },
        { "kbEditor",                                "Editor (" .. app_name(vars.editor, "PROCEDURES") .. ")" },
        { "kbFileExplorer",                          "Files (" .. app_name(vars.fileExplorer, "Fuel handling") .. ")" },
        { "kbAudioSettings",                         "Audio settings (" .. vars.audioSettings .. ")" },
        { "kbStarApp",                               "Star key (" .. tostring(vars.starApp) .. ")" },
        { "kbFavorites",                             "Favourites / bookmarks in the active window" },
    } },
    { "Shell", {
        { "kbLauncher",                              "App launcher (tap Super)" },
        { "kbCheatsheet",                            "This cheatsheet" },
        { "kbShowSidebar",                           "Notification log" },
        { "kbShowPanels",                            "Dashboard" },
        { "kbCalendar",                              "Calendar: entries and reminders" },
        { "kbClearNotifs",                           "Clear notifications" },
        { "kbTools",                                 "Tool rack: screenshot, text grab, colour, emoji, clipboard, cheatsheet" },
        { "kbPick",                                  "Pick mode: point at a part of the shell to see its name in the code" },
        { "kbApps",                                  "Apparatus rack: every app the shell has" },
        { "kbClipboard",                             "Clipboard history (⇧Del erases an entry)" },
        { "kbClipboardPasteLatest",                  "Type out latest clipboard entry" },
        { "kbEmoji",                                 "Emoji picker" },
        { "kbSymbols",                               "Symbol picker" },
        { "CTRL + SUPER + SHIFT + R",                "Kill shell" },
        { "CTRL + SUPER + ALT + R",                  "Restart shell" },
    } },
    { "Session", {
        { "kbLock",                                  "Lock screen" },
        { "kbRestoreLock",                           "Restore lock screen (if the shell crashed)" },
        { "kbSleep",                                 "Sleep" },
        { "kbSession",                               "Session menu (log out, power)" },
    } },
    { "Screenshots & recording", {
        { "kbScreenshotFreeze",                      "Screenshot region or window (frozen) to preview" },
        { "kbScreenshotScreen",                      "Screenshot screen to preview" },
        { "kbScreenshotWindow",                      "Screenshot active window to preview" },
        { "kbScreenshotRegion",                      "Screenshot region" },
        { "kbRecord",                                "Record screen" },
        { "kbRecordSound",                           "Record screen with sound" },
        { "kbRecordRegion",                          "Record region" },
        { "kbColorPicker",                           "Pick colour to clipboard" },
    } },
    { "Screen", {
        { "kbScreenZoomIn",                          "Scale up the screen under the pointer" },
        { "kbScreenZoomOut",                         "Scale it down (both last until restart)" },
    } },
    { "Media & hardware", {
        { { vars.kbMediaToggle, "XF86AudioPlay", "XF86AudioPause" }, "Play / pause" },
        { { vars.kbMediaNext, "XF86AudioNext" },     "Next track" },
        { { vars.kbMediaPrev, "XF86AudioPrev" },     "Previous track" },
        { { vars.kbMediaStop, "XF86AudioStop" },     "Stop" },
        { { vars.kbVolumeMute, "XF86AudioMute" },    "Mute output" },
        { "XF86AudioMicMute",                        "Mute microphone" },
        { { "XF86AudioRaiseVolume", "XF86AudioLowerVolume" }, "Volume ±" .. vars.volumeStep .. "%" },
        { { "XF86MonBrightnessUp", "XF86MonBrightnessDown" }, "Brightness" },
        { "kbNightLight",                            "Night light off / on" },
    } },
    { "Mode layer", {
        { "kbModeLayer",                             "Lock the layer on; again, or Esc, lets go" },
        { "Arrows / H J K L",                        "Focus window in direction" },
        { "SHIFT + Arrows / H J K L",                "Move window in direction" },
        { "CTRL + Arrows / H J K L",                 "Resize window" },
        { "1-0",                                     "Go to workspace 1–10" },
        { "SHIFT + 1-0",                             "Move window to workspace 1–10" },
        { "Page_Up / Page_Down",                     "Previous / next workspace" },
        { "F / M / Space / C / Q",                   "Fullscreen, maximise, float, centre, close" },
    } },
}

-- Mirrors gestures.lua. The special workspace cycle order comes from
-- gestures.lua itself (hyprland.lua requires it first, so this just gets the
-- loaded module).
local ok_g, g = pcall(require, "conf.gestures")
local special_order = ok_g and type(g) == "table" and g.special_order or {}
local special_labels = {}
for i, n in ipairs(special_order) do
    special_labels[i] = n == "special" and "scratchpad" or n
end
local special_cycle = #special_labels > 0
    and " (" .. table.concat(special_labels, " → ") .. ")" or ""

-- The touchscreen's set is listed only where there is one: a screen marked
-- `touch` in settings.json's monitors.<host> (screens.lua).
local ok_s, screens = pcall(require, "screens")
local has_touch = false
if ok_s and type(screens) == "table" then
    for _, s in ipairs(screens) do
        has_touch = has_touch or s.touch == true
    end
end

local gestures = {
    { "Touchpad", {
        { "",          3, "swipe ← →",       "Switch workspace (follows your fingers)" },
        { "",          3, "swipe ← →",       "…with a special workspace open: ← next / → previous special workspace" .. special_cycle },
        { "",          3, "swipe ↑",         "Toggle scratchpad / close open special workspace" },
        { "",          3, "swipe ↓",         "Screenshot region to clipboard" },
        { "",          3, "pinch",           "Toggle fullscreen" },
        { "",          3, "spread + twist",  "Volume knob (clockwise = louder)" },
        { "",          3, "spread + slide",  "Next track (right) / previous (left)" },
        { "",          4, "swipe ← →",       "Carry window to next / previous workspace" },
        { "",          4, "swipe ↑ (then ← →)", "Fuel map: the line of workspaces; carry on sideways to pick one, let go to go there (back down: no change)" },
        { "",          4, "spread",          "Tool rack" },
        { "",          2, "swipe on the OSK", "Move the on-screen keyboard (pointer over it)" },
    } },
    { "Touchpad + modifiers", {
        { "SUPER",     3, "swipe",           "Move window" },
        { "SUPER ALT", 3, "swipe",           "Resize window" },
        { "ALT",       3, "swipe ↑",         "Toggle floating" },
        { "ALT",       3, "slide ← →",       "Seek in playing media" },
        { "SUPER",     2, "pinch / spread",  "Magnifier at cursor" },
        { "SUPER",     3, "pinch / spread",  "Fade active window (together) / solid (apart)" },
        { "SUPER",     4, "pinch",           "Close window" },
        { "SUPER",     4, "spread",          "Grow the gaps (back in: shrink them)" },
        { "SUPER",     4, "slide ↑ ↓",       "Screen brightness" },
    } },
    { "Touchpad in a Moonlight stream", {
        { "",          3, "any of the above", "Done on the machine streamed, while the stream has the system keys (Ctrl+Alt+Shift+K)" },
        { "",          4, "any of the above", "The same; the fuel map opens and closes instead of following your fingers" },
        { "SUPER",     3, "any",             "Not passed on: drag with Super and a mouse button instead" },
    } },
}
if has_touch then
    table.insert(gestures, 2, { "Touchscreen", {
        { "", 3, "swipe ← →",        "Next / previous workspace, or special workspace while one is open" },
        { "", 3, "swipe ↑",          "Toggle scratchpad / close open special workspace" },
        { "", 3, "swipe ↓",          "Screenshot region to clipboard" },
        { "", 3, "pinch",            "Toggle fullscreen" },
        { "", 4, "swipe ← →",        "Carry window to next / previous workspace" },
        { "", 4, "swipe ↑",          "Fuel map: the line of workspaces (tap one to go there)" },
        { "", 4, "pinch",            "Close window" },
        { "", 4, "spread",           "Tool rack" },
        { "", 1, "tap / stroke at a drawer's edge", "Bring that drawer out (the shell's frame)" },
        { "", 2, "drag on its keys", "Move the on-screen keyboard" },
    } })
end

---------------------------------------------------------------------------
-- Key-name prettifying
---------------------------------------------------------------------------
local names = {
    super = "Super", super_l = "Super", ctrl = "Ctrl", alt = "Alt", shift = "Shift",
    mouse_down = "Scroll ↓", mouse_up = "Scroll ↑", ["mouse:272"] = "Left click", ["mouse:273"] = "Right click",
    page_down = "PgDn", page_up = "PgUp", backslash = "\\", comma = ",", period = ".", slash = "/",
    minus = "-", equal = "=", escape = "Esc", backspace = "Backspace", delete = "Del", space = "Space",
    tab = "Tab", arrows = "← ↑ ↓ →", print = "Print", left = "←", right = "→", up = "↑", down = "↓",
    xf86audioplay = "Play", xf86audiopause = "Pause", xf86audionext = "Next", xf86audioprev = "Prev",
    xf86audiostop = "Stop", xf86audiomute = "Mute", xf86audiomicmute = "Mic mute",
    xf86audioraisevolume = "Vol +", xf86audiolowervolume = "Vol −",
    xf86monbrightnessup = "Bright +", xf86monbrightnessdown = "Bright −",
}

local function combo(str)
    local out, seen = {}, {}
    for raw in str:gmatch("[^+]+") do
        local tok = raw:match("^%s*(.-)%s*$")
        local label = names[tok:lower()] or (#tok == 1 and tok:upper() or tok)
        if not seen[label] then -- "SUPER + SUPER_L" → just "Super"
            seen[label] = true
            out[#out + 1] = label
        end
    end
    return out
end

-- Resolve an entry's key spec to a list of combos (each a list of labels).
local function resolve(spec, acc)
    acc = acc or {}
    if type(spec) == "table" then
        for _, s in ipairs(spec) do resolve(s, acc) end
    elseif type(spec) == "string" and spec:match("%S") then
        local v = vars[spec]
        if v ~= nil then return resolve(v, acc) end
        acc[#acc + 1] = combo(spec)
    end
    return acc
end

---------------------------------------------------------------------------
-- Tiny JSON encoder (arrays and string-keyed objects only)
---------------------------------------------------------------------------
local function encode(v)
    local t = type(v)
    if t == "string" then
        return '"' .. v:gsub('[%c"\\]', function(c)
            return ({ ['"'] = '\\"', ["\\"] = "\\\\", ["\n"] = "\\n", ["\t"] = "\\t" })[c]
                or string.format("\\u%04x", c:byte())
        end) .. '"'
    elseif t == "number" or t == "boolean" then
        return tostring(v)
    elseif t == "table" then
        local parts = {}
        if v[1] ~= nil or next(v) == nil then
            for _, x in ipairs(v) do parts[#parts + 1] = encode(x) end
            return "[" .. table.concat(parts, ",") .. "]"
        end
        for k, x in pairs(v) do parts[#parts + 1] = encode(tostring(k)) .. ":" .. encode(x) end
        return "{" .. table.concat(parts, ",") .. "}"
    end
    return "null"
end

---------------------------------------------------------------------------
-- Build and write
---------------------------------------------------------------------------
local sections = {}
for _, sec in ipairs(keybinds) do
    local items = {}
    for _, e in ipairs(sec[2]) do
        local keys = resolve(e[1])
        if #keys > 0 then items[#items + 1] = { keys = keys, desc = e[2] } end
    end
    sections[#sections + 1] = { title = sec[1], kind = "keys", items = items }
end
for _, sec in ipairs(gestures) do
    local items = {}
    for _, e in ipairs(sec[2]) do
        items[#items + 1] = { mods = e[1] ~= "" and combo((e[1]:gsub(" ", " + "))) or {},
            fingers = e[2], motion = e[3], desc = e[4] }
    end
    sections[#sections + 1] = { title = sec[1], kind = "gestures", items = items }
end

local dir = os.getenv("XDG_RUNTIME_DIR") or "/tmp"
local f = io.open(dir .. "/hypr-cheatsheet.json", "w")
if f then
    f:write(encode({ sections = sections }))
    f:close()
end
