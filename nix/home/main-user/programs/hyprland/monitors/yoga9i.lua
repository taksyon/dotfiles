-- nix/home/main-user/programs/hyprland/monitors/yoga9i.lua
-- Lenovo Yoga 9 (Intel): 14" OLED, 2880x1800@120. The screen itself is in
-- settings.json (monitors.yoga9i), applied by hyprland.lua.
-- Linked to ~/.config/hypr/monitors.lua on this host only (programs/hyprland).

-- Returned values are read by conf/autostart.lua
return {
    -- DPI for XWayland apps: 96 * scale
    xftDpi = 144,
}
