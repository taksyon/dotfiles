-- Vengeance desktop: two LG UltraGear 4K panels side by side, 3840x2160@240.
-- DP-3 (primary) on the left, DP-2 on the right.
-- Linked to ~/.config/hypr/monitors.lua on this host only (programs/hyprland).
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

-- Each screen gets its own set of workspaces: 1-10 on DP-3, 11-20 on DP-2.
-- The Super+1..0 binds (conf/keybinds.lua) go to that number within the focused
-- workspace's group of 10, so on DP-2 they reach 11-20. 1 and 11 are where
-- each screen starts. Persistent like 1-10 in conf/rules.lua (hyprland.lua
-- runs this file first; rules.lua adds its own persistent rule for 1-10; `hyprctl
-- workspacerules` shows whether the monitor here survived that).
for i = 1, 20 do
    local left = i <= 10
    hl.workspace_rule({
        workspace  = tostring(i),
        monitor    = left and "DP-3" or "DP-2",
        default    = i == 1 or i == 11,
        persistent = true,
    })
end

-- Returned values are read by conf/autostart.lua
return {
    -- DPI for XWayland apps: 96 * scale. 144 = what this host used before.
    xftDpi = 144,
}
