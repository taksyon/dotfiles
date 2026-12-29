-- nix/home/main-user/programs/hyprland/conf/colours.lua
-- The colour scheme, as hex strings without '#' (e.g. "ff474c"):
-- criticality's dark one, fixed, as in programs/app-colours (which has the
-- other programs'), and over it the shell's own, where it writes them
-- (colours.apps in its settings).
local colours = {
    primary          = "ff474c",
    onPrimary        = "2b0607",
    inversePrimary   = "cc3a3e",
    secondary        = "4fd8c4",
    outline          = "6e7681",
    onSurfaceVariant = "8b949e",
    surfaceContainer = "0f0f0f",
}

-- dofile, not require: Hyprland watches what require finds and reads the
-- whole config again at every write of it. The shell says when the colours
-- are new instead (criticalityRecolour, conf/looks.lua). Whatever is wrong
-- with the file (none, empty, half written), the fixed colours stand.
local state = os.getenv("XDG_STATE_HOME") or ((os.getenv("HOME") or "") .. "/.local/state")
local ok, shell = pcall(dofile, state .. "/criticality/app-colours/hyprland.lua")
if ok and type(shell) == "table" then
    for name in pairs(colours) do
        local hex = shell[name]
        if type(hex) == "string" and hex:match("^%x%x%x%x%x%x$") then colours[name] = hex end
    end
end

return colours
