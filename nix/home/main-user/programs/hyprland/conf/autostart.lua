-- nix/home/main-user/programs/hyprland/conf/autostart.lua
-- Started with Hyprland. (criticality-shell itself is started by
-- criticality.lua's setup, in conf/keybinds.lua.)

local vars = require("conf.vars")
-- this host's screens (~/.config/hypr/monitors.lua, from monitors/<host>.lua)
local ok_mon, monitors = pcall(require, "monitors")
if not ok_mon or type(monitors) ~= "table" then monitors = {} end

hl.on("hyprland.start", function()
    -- The keyring's Secret Service (PAM unlocks the "login" keyring at login)
    hl.exec_cmd("gnome-keyring-daemon --start --components=secrets")

    -- Clipboard history, for the clipboard picker (vars.kbClipboard)
    hl.exec_cmd("wl-paste --type text --watch cliphist store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")

    -- Cursor (home.pointerCursor sets it everywhere else)
    hl.exec_cmd("hyprctl setcursor " .. vars.cursorTheme .. " " .. vars.cursorSize)

    -- Bluetooth headsets' media buttons, to MPRIS players
    hl.exec_cmd("mpris-proxy")

    hl.exec_cmd("protonvpn-app --start-minimized")

    -- Tell XWayland apps how much to scale (96 * monitor scale; set per host
    -- in monitors/<hostname>.lua)
    hl.exec_cmd("echo 'Xft.dpi: " .. tostring(monitors.xftDpi or 144) .. "' | xrdb -merge")

    -- A foot terminal waiting in the scratchpad ("special" workspace, the one
    -- the 3-finger swipe up toggles). "silent" keeps it from opening the
    -- scratchpad at login.
    hl.dispatch(hl.dsp.exec_cmd("foot", { workspace = "special:special silent" }))
    -- btop waiting in the "sysmon" special workspace, so swiping sideways from
    -- the scratchpad lands on it. Same app-id/title as vars.specialApps.sysmon,
    -- so kbSystemMonitorWs finds this window instead of starting another.
    hl.dispatch(hl.dsp.exec_cmd("foot -a btop -T btop btop", { workspace = "special:sysmon silent" }))
    hl.dispatch(hl.dsp.exec_cmd("foot -a yazi -T yazi yazi", { workspace = "special:explorer silent" }))
end)
