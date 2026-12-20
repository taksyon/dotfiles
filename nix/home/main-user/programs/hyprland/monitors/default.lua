-- nix/home/main-user/programs/hyprland/monitors/default.lua
-- Hosts without their own monitors/<host>.lua get this one: no extra monitor
-- rules (the catch-all in hyprland.lua applies).
return {
    -- DPI for XWayland apps: 96 * scale. 144 = what every host used before.
    xftDpi = 144,
}
