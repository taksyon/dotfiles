-- Lenovo Yoga 9 (Intel): 14" OLED, 2880x1800@120.
-- Linked to ~/.config/caelestia/hypr-monitors.lua on this host only (caelestia.nix).
hl.monitor({
    output   = "eDP-1",
    mode     = "2880x1800@120",
    position = "auto",
    scale    = 1.6,
    vrr      = 0,
    cm       = "srgb",
})

-- Returned values are read by hypr-user.lua
return {
    -- DPI for XWayland apps: 96 * scale
    xftDpi = 144,
}
