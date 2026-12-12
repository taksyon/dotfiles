-- Vengeance desktop: two LG UltraGear 4K panels side by side, 3840x2160@240.
-- DP-3 (primary) on the left, DP-2 on the right.
-- Linked to ~/.config/caelestia/hypr-monitors.lua on this host only (caelestia.nix).
-- At scale 1.6 each panel is 2400 logical px wide, so DP-2 starts at x=2400.
hl.monitor({
    output   = "DP-3",
    mode     = "3840x2160@240",
    position = "0x0",
    scale    = 1.6,
    vrr      = 0,
    -- cm       = "srgb",
})
hl.monitor({
    output   = "DP-2",
    mode     = "3840x2160@240",
    position = "2400x0",
    scale    = 1.6,
    vrr      = 0,
    -- cm       = "srgb",
})

-- Returned values are read by hypr-user.lua
return {
    -- DPI for XWayland apps: 96 * scale. 144 = what this host used before.
    xftDpi = 144,
}
