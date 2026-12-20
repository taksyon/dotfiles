-- nix/home/main-user/programs/hyprland/conf/colours.lua
-- The colour scheme, as hex strings without '#' (e.g. "ff474c").
--
-- The Caelestia CLI writes the current scheme to ~/.config/hypr/scheme/
-- current.lua whenever it switches (`caelestia scheme set`, theme.enableHypr
-- in its cli.json) and Hyprland reloads. Until it first has, these are the
-- criticality scheme's dark colours, so a fresh machine starts the same.
local fallback = {
    primary          = "ff474c",
    onPrimary        = "2b0607",
    inversePrimary   = "cc3a3e",
    secondary        = "4fd8c4",
    outline          = "6e7681",
    onSurfaceVariant = "8b949e",
    surfaceContainer = "0f0f0f",
}

local ok, scheme = pcall(require, "scheme.current")
if not ok or type(scheme) ~= "table" then
    return fallback
end
return setmetatable(scheme, { __index = fallback })
