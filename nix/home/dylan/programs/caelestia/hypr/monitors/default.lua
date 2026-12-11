-- Hosts without their own monitors/<host>.lua get this one: no extra monitor
-- rules (Caelestia's catch-all plus the shared ones in hypr-user.lua apply).
return {
    -- DPI for XWayland apps: 96 * scale. 144 = what every host used before.
    xftDpi = 144,
}
