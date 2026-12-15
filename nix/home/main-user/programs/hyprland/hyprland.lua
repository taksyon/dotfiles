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
--   conf/gestures.lua    touchpad gestures
--   conf/keybinds.lua    keybinds (criticality-shell's go through criticality.lua)
--   conf/cheatsheet.lua  the list the shell's cheatsheet card shows
--   monitors.lua         this machine's screens (monitors/<host>.lua)
--   criticality.lua      the shell's part, from its package
--
-- ~/.config/hypr/scheme/ is the Caelestia CLI's (it writes current.lua there).

-- Hyprland looks for modules next to the real hyprland.lua, which is the
-- dotfiles checkout (this file is a symlink): look in ~/.config/hypr first,
-- where monitors.lua, criticality.lua and scheme/ are.
local hypr = (os.getenv("XDG_CONFIG_HOME") or (os.getenv("HOME") .. "/.config")) .. "/hypr"
package.path = hypr .. "/?.lua;" .. hypr .. "/?/init.lua;" .. package.path

-- Any screen without a rule of its own: its preferred mode, placed
-- automatically, unscaled. monitors.lua sets this machine's.
hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = 1,
})

-- This host's screens first: its workspace rules come before the shared
-- ones in conf/rules.lua. (pcall: a broken monitors file shouldn't stop
-- the rest of the config.)
local ok, err = pcall(require, "monitors")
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
