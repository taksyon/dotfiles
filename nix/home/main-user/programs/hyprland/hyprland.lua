-- nix/home/main-user/programs/hyprland/hyprland.lua
-- Hyprland, with criticality-shell. Lua config (Hyprland 0.57+).
--
-- Everything here is linked from the dotfiles (nix/home/main-user/programs/
-- hyprland), so an edit applies when you save it: Hyprland reloads by
-- itself. What lives where:
--
--   conf/vars.lua        apps, touchpad, looks, and every key
--   conf/colours.lua     the colour scheme (the Caelestia CLI's, or a fallback)
--   conf/env.lua         environment variables
--   conf/looks.lua       layout, gaps, borders, blur, animations, misc
--   conf/input.lua       keyboard and touchpad
--   conf/rules.lua       window, workspace and layer rules
--   conf/autostart.lua   what starts with Hyprland
--   conf/gestures.lua    touchpad and touchscreen gestures
--   conf/keybinds.lua    keybinds (criticality-shell's go through criticality.lua)
--   conf/cheatsheet.lua  the list the shell's cheatsheet card shows
--   screens.lua          this machine's screens (settings.json's monitors.<host>)
--   monitors.lua         the rest of its monitor config (monitors/<host>.lua)
--   criticality.lua      the shell's part, from its package
--
-- ~/.config/hypr/scheme/ is the Caelestia CLI's (it writes current.lua there).

-- Hyprland looks for modules next to the real hyprland.lua, which is the
-- dotfiles checkout (this file is a symlink): look in ~/.config/hypr first,
-- where screens.lua, monitors.lua, criticality.lua and scheme/ are.
local hypr = (os.getenv("XDG_CONFIG_HOME") or (os.getenv("HOME") .. "/.config")) .. "/hypr"
package.path = hypr .. "/?.lua;" .. hypr .. "/?/init.lua;" .. package.path

-- Any screen without a rule of its own: its preferred mode, placed
-- automatically, unscaled. screens.lua sets this machine's.
hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = 1,
})

-- This machine's screens, from settings.json's `monitors.<host>` (home-manager
-- writes them to screens.lua): each entry is an hl.monitor table, plus
-- `primary`, which only the login screen uses, and `touch` on the screen a
-- touchscreen is part of. With more than one screen,
-- each gets its own group of 10 workspaces in the order listed (1-10, 11-20,
-- ...; Super+1..0 stay within the focused group), persistent like 1-10 in
-- conf/rules.lua and before its rules, so these keep their screen.
local ok, screens = pcall(require, "screens")
if not ok or type(screens) ~= "table" then
    if not ok then
        hl.notification.create({ text = "screens.lua: " .. tostring(screens), timeout = 5000, icon = 0 })
    end
    screens = {}
end
for _, screen in ipairs(screens) do
    local rule = {}
    for k, v in pairs(screen) do
        if k ~= "primary" and k ~= "touch" then rule[k] = v end
    end
    hl.monitor(rule)
    -- Touches and the pen land on their own screen: unbound, they follow
    -- whichever screen has focus.
    if screen.touch then
        hl.config({ input = {
            touchdevice = { output = screen.output },
            tablet      = { output = screen.output },
        } })
    end
end
if #screens > 1 then
    for group, screen in ipairs(screens) do
        for i = 1, 10 do
            local ws = (group - 1) * 10 + i
            hl.workspace_rule({
                workspace  = tostring(ws),
                monitor    = screen.output,
                default    = i == 1,
                persistent = true,
            })
        end
    end
end

-- The rest of this host's monitor config (monitors/<host>.lua). (pcall: a
-- broken monitors file shouldn't stop the rest of the config.)
local err
ok, err = pcall(require, "monitors")
if not ok then
    hl.notification.create({ text = "monitors.lua: " .. tostring(err), timeout = 5000, icon = 0 })
end

require("conf.env")
require("conf.looks")
require("conf.input")
require("conf.rules")
require("conf.autostart")
require("conf.gestures")
require("conf.keybinds")

-- (pcall: a broken cheatsheet.lua must not stop the rest of the config)
ok, err = pcall(require, "conf.cheatsheet")
if not ok then
    hl.notification.create({ text = "cheatsheet.lua: " .. tostring(err), timeout = 5000, icon = 0 })
end
