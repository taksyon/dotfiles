-- nix/home/main-user/programs/hyprland/monitors/legion7a.lua
-- Lenovo Legion 7a (16AGP11): Samsung ATNA60HU02 16" OLED, 2560x1600, up to 240Hz.
-- Linked to ~/.config/hypr/monitors.lua on this host only (programs/hyprland).
-- Don't force the Yoga's 2880x1800 here: it isn't a mode this panel has, so it
-- gets rescaled (blurry + everything ~10% smaller).
-- The screen itself (mode, scale, VRR, colour management) is in settings.json
-- (monitors.legion7a), applied by hyprland.lua. 1.6 divides 2560x1600 evenly
-- (1600x1000 logical); Hyprland rejects/rounds scales that don't, e.g. 1.5
-- would give 1706.67px. VRR stays off: on OLED it flickers at low frame rates.

-- Hardware cursors on. Hyprland turns them off by default whenever an NVIDIA
-- GPU is present, but this panel is driven by the AMD iGPU, where they work.
-- With them off, nothing ever takes over the cursor plane the login screen
-- (SDDM/KWin) left in the middle of the screen, so it kept showing whatever
-- memory it pointed at: 4 garbled vertical bars over everything, missing from
-- screenshots, colours changing as other apps reused that memory.
hl.config({
    cursor = {
        no_hardware_cursors = false,
    },
})

-- Returned values are read by conf/autostart.lua
return {
    -- DPI for XWayland apps (they scale themselves, see force_zero_scaling):
    -- 96 * scale
    xftDpi = 154,
}
