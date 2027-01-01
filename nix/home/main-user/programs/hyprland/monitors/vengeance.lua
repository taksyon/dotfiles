-- nix/home/main-user/programs/hyprland/monitors/vengeance.lua
-- Vengeance desktop: two LG UltraGear 4K panels, DP-3 above DP-2. The screens
-- themselves (modes, positions, scale, which is primary) and their workspace
-- groups are in settings.json (monitors.vengeance), applied by hyprland.lua.
-- Linked to ~/.config/hypr/monitors.lua on this host only (programs/hyprland).

-- Returned values are read by conf/autostart.lua
return {
    -- DPI for XWayland apps: 96 * scale. 144 = what this host used before.
    xftDpi = 144,
}
