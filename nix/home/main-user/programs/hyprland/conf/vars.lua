-- nix/home/main-user/programs/hyprland/conf/vars.lua
-- Your Hyprland settings in one place: apps, touchpad, looks, and every key.
-- The rest of conf/ reads these; edit and save, and Hyprland reloads.
-- Keys are "MODS + Key", or a list of them; "" or false binds nothing.

local scheme = require("conf.colours")

return {
    ------------------
    ---- HYPRLAND ----
    ------------------

    -- Apps
    terminal                     = "foot",
    browser                      = "firefox",
    -- "shell" is criticality-shell's own (PROCEDURES, the text editor, and
    -- Fuel handling, the file manager: the key brings it out and puts it
    -- away); anything else is a command to start, "code" or "thunar" say
    editor                       = "shell",
    fileExplorer                 = "shell",
    audioSettings                = "pavucontrol",
    -- What the star key at the bottom of the Yoga's side column starts
    -- (kbStarApp): any command
    starApp                      = "foot",
    -- What the star key by Insert presses in the active window (kbFavorites).
    -- No shortcut means "favourites" everywhere: this one opens the
    -- bookmarks in Firefox and the Chromium browsers. favoritesByClass
    -- overrides it for windows whose class contains the name.
    favoritesShortcut            = { mods = "CTRL SHIFT", key = "O" },
    favoritesByClass             = {
        thunar = { mods = "CTRL", key = "B" }, -- the shortcuts side pane
    },

    -- Touchpad
    touchpadDisableTyping        = true,
    -- Global factor: only Quickshell's layer surfaces (criticality-shell)
    -- end up using it, since Qt scrolls 1:1 with what it gets. App windows
    -- get touchpadWindowScrollFactor instead (rule in conf/input.lua).
    touchpadScrollFactor         = 1,
    touchpadWindowScrollFactor   = 0.6,
    -- foot windows (foot, and the yazi/btop ones it's launched as): foot turns
    -- touchpad scroll into one wheel event per text line for TUI apps (yazi,
    -- btop, nvim), so 0.3 made them move one item per swipe. foot scales its
    -- own scrollback with scrollback.multiplier (shell.nix) instead.
    touchpadTerminalScrollFactor = 1,
    -- Kinetic scrolling: a two-finger flick keeps an app window scrolling
    -- after the fingers lift, and a touch stops it (the hypr-kinetic-scroll
    -- plugin, loaded in conf/input.lua). false unloads it on save. Browsers
    -- are left to their own, and so is criticality-shell, which coasts by
    -- itself.
    kineticScroll                = true,
    -- How hard a flick throws: the coast starts at this many times the
    -- speed the fingers had.
    kineticScrollPush            = 1.25,
    -- How much of its speed the coast keeps from one 16 ms step to the
    -- next, under 1: higher glides further (0.95 long, 0.88 short).
    kineticScrollGlide           = 0.92,
    -- Window classes (exact, as `hyprctl clients` gives them) that get no
    -- coast: the shell's own windows, and the file and process lists, where
    -- one step is one row.
    kineticScrollOff             = { "org.quickshell", "yazi", "btop" },
    gestureFingers               = 3,
    workspaceSwipeFingers        = 3,
    gestureFingersMore           = 4,

    -- Blur
    blurEnabled                  = true,
    blurSpecialWs                = false,
    blurPopups                   = true,
    blurInputMethods             = true,
    blurSize                     = 8,
    blurPasses                   = 2,
    blurXray                     = false,

    -- Shadow
    shadowEnabled                = false,
    shadowRange                  = 15,
    shadowRenderPower            = 4,
    shadowColour                 = "rgba(" .. scheme.inversePrimary .. "10)",

    -- Gaps
    workspaceGaps                = 20,
    windowGapsIn                 = 5,
    windowGapsOut                = 10,
    singleWindowGapsOut          = 20,

    -- Window styling
    windowOpacity                = 0.95,
    windowRounding               = 15,
    windowRoundingPower          = 2,
    windowBorderSize             = 2,
    activeWindowBorderColour     = "rgba(" .. scheme.primary .. "80)",
    inactiveWindowBorderColour   = "rgba(" .. scheme.onSurfaceVariant .. "66)",

    -- Misc
    volumeStep                   = 5,
    volumeMax                    = 150,
    cursorTheme                  = "Sweet-cursors",
    cursorSize                   = 24,
    -- (suspend, then hibernate, where the machine may: vengeance only suspends)
    sleepGestureCmd              = "systemctl sleep",
    specialWsCloseAny            = true,

    -- ━━━━━━━━━━━━━━━━━━
    --    ▖▖    ▌ ▘   ▌
    --    ▙▘█▌▌▌▛▌▌▛▌▛▌▛▘
    --    ▌▌▙▖▙▌▙▌▌▌▌▙▌▄▌
    --        ▄▌
    -- ━━━━━━━━━━━━━━━━━━

    -- Modifier only, the actual binds will be mod + 0-9. These should be strings and not arrays.
    kbGoToWs                     = "SUPER",
    kbGoToWsGroup                = "CTRL + SUPER",
    kbMoveWinToWs                = "SUPER + ALT",
    kbMoveWinToWsSilent          = "SUPER + SHIFT",
    kbMoveWinToWsGroup           = "CTRL + SUPER + ALT",

    -- All the following binds can be either an array of binds to bind multiple keys, or a single string.

    -- Workspaces
    kbMoveWinToWsSpecial         = { "SUPER + ALT + S", "CTRL + SUPER + SHIFT + Up" },
    kbMoveWinFromWsSpecial       = "CTRL + SUPER + SHIFT + Down",
    kbMoveWinToWsNext            = { "SUPER + ALT + mouse_down", "SUPER + ALT + Page_Down", "CTRL + SUPER + SHIFT + Right" },
    kbMoveWinToWsPrev            = { "SUPER + ALT + mouse_up", "SUPER + ALT + Page_Up", "CTRL + SUPER + SHIFT + Left" },
    kbNextWs                     = { "SUPER + mouse_down", "CTRL + SUPER + Right", "SUPER + Page_Down" },
    kbPrevWs                     = { "SUPER + mouse_up", "CTRL + SUPER + Left", "SUPER + Page_Up" },
    kbNextWsGroup                = "CTRL + SUPER + mouse_down",
    kbPrevWsGroup                = "CTRL + SUPER + mouse_up",

    -- Window Group
    kbWindowCycleNext            = "ALT + TAB",
    kbWindowCyclePrev            = "SHIFT + ALT + TAB",
    kbWindowGroupCycleNext       = "CTRL + ALT + TAB",
    kbWindowGroupCyclePrev       = "CTRL + SHIFT + ALT + TAB",
    kbUngroup                    = "SUPER + U",
    kbToggleGroup                = "SUPER + Comma",
    kbGroupLockActive            = "SUPER + SHIFT + Comma",

    -- Window Actions
    kbWindowDecreaseWidth        = { "SUPER + Minus", "SUPER + ALT + Left" },
    kbWindowIncreaseWidth        = { "SUPER + Equal", "SUPER + ALT + Right" },
    kbWindowDecreaseHeight       = { "SUPER + SHIFT + Minus", "SUPER + ALT + Up" },
    kbWindowIncreaseHeight       = { "SUPER + SHIFT + Equal", "SUPER + ALT + Down" },

    kbMoveWindow                 = "SUPER + Z",
    kbResizeWindow               = "SUPER + X",
    kbCenterWindow               = "CTRL + SUPER + Backslash",
    kbNormalizeWindow            = "CTRL + SUPER + ALT + Backslash",
    kbWindowPip                  = "SUPER + ALT + Backslash",
    kbPinWindow                  = "SUPER + P",
    kbWindowFullscreen           = "SUPER + F",
    kbWindowBorderedFullscreen   = "SUPER + ALT + F",
    kbToggleWindowFloating       = "SUPER + ALT + Space",
    kbCloseWindow                = "SUPER + Q",

    -- Special workspaces toggles
    kbSpecialWs                  = "SUPER + S",
    kbSystemMonitorWs            = "CTRL + SHIFT + Escape",
    kbMusicWs                    = "SUPER + M",
    kbCommunicationWs            = "SUPER + D",
    kbTodoWs                     = "SUPER + R",

    -- Apps
    kbTerminal                   = "SUPER + T",
    kbBrowser                    = "SUPER + W",
    kbEditor                     = "SUPER + C",
    kbFileExplorer               = "SUPER + E",
    kbAudioSettings              = { "CTRL + ALT + V", "XF86Launch2" }, -- and the speaker-with-a-gear key
    kbStarApp                    = "XF86Launch1",                       -- the star at the bottom of the side column (starApp)
    kbFavorites                  = "XF86Favorites",                     -- the star by Insert (favoritesShortcut)

    -- Utilities (screenshots: criticality-shell's shutter, then its preview)
    kbScreenshotFreeze           = "Print",                   -- pick a region or window
    kbScreenshotScreen           = "SUPER + Print",           -- the focused screen
    kbScreenshotWindow           = "SUPER + SHIFT + S",       -- the active window
    kbScreenshotRegion           = "SUPER + SHIFT + ALT + S", -- pick, like Print
    kbRecord                     = "CTRL + ALT + R",
    kbRecordSound                = "SUPER + ALT + R",
    kbRecordRegion               = "SUPER + SHIFT + ALT + R",
    kbColorPicker                = "SUPER + SHIFT + C",

    -- The scale of the screen under the pointer, a step at a time. Until
    -- Hyprland restarts or reloads its config: nothing is written down.
    kbScreenZoomIn               = "CTRL + SUPER + Equal",
    kbScreenZoomOut              = "CTRL + SUPER + Minus",

    -- Media
    kbMediaToggle                = "CTRL + SUPER + Space",
    kbMediaNext                  = "CTRL + SUPER + SHIFT + Period", -- >
    kbMediaPrev                  = "CTRL + SUPER + SHIFT + Comma",  -- <
    kbMediaStop                  = "CTRL + SUPER + Backspace",
    kbVolumeMute                 = "SUPER + SHIFT + M",

    -- Misc
    kbLauncher                   = "SUPER + SUPER_L",
    kbSession                    = "CTRL + ALT + Delete",
    kbShowSidebar                = "SUPER + N",
    kbClearNotifs                = "CTRL + ALT + C",
    kbShowPanels                 = "SUPER + K",         -- the dashboard
    kbCalendar                   = "SUPER + SHIFT + K", -- the full calendar
    kbCheatsheet                 = "SUPER + Slash",     -- keybind/gesture cheatsheet
    kbTools                      = "SUPER + G",         -- the tool rack (and 4-finger spread)
    kbPick                       = "SUPER + F12",       -- the shell's pick mode: what a thing is called in the code
    kbApps                       = "SUPER + A",         -- the apparatus rack: every app the shell has
    kbLock                       = "SUPER + L",
    kbRestoreLock                = "SUPER + ALT + L",
    kbSleep                      = "SUPER + SHIFT + L",
    kbNightLight                 = "XF86Launch3", -- the eye key: the blue-light filter (gammastep) off / on

    -- The mode layer: this key locks it on, and the same key or Escape lets
    -- go (the bar shows a lamp meanwhile). While it is on, plain keys move
    -- around without Super; conf/keybinds.lua has the list. "code:248" is
    -- the Yoga's Fn+F9 "mode" key, which the kernel has no name for.
    kbModeLayer                  = "code:248",
    modeLayerName                = "MODE",

    -- Clipboard (the shell's history; Shift+Delete there erases) and emoji picker
    kbClipboard                  = "SUPER + V",
    kbClipboardPasteLatest       = "CTRL + SHIFT + ALT + V",
    kbEmoji                      = "SUPER + Period",
    kbSymbols                    = "SUPER + SHIFT + Period",

    -- The special workspaces' apps (kbMusicWs and the rest): opening one
    -- starts what isn't running and fetches stray windows there (move).
    -- match: window fields that must contain these strings.
    specialApps                  = {
        communication = {
            discord  = { match = { { class = "discord" } }, command = { "discord" }, move = true },
            whatsapp = { match = { { class = "whatsapp" } }, move = true },
        },
        music = {
            spotify = {
                match   = { { class = "Spotify" }, { initial_title = "Spotify" }, { initial_title = "Spotify Free" } },
                command = { "spotify" },
                move    = true,
            },
            feishin = { match = { { class = "feishin" } }, move = true },
            -- its website in a Firefox of its own (programs/apple-music.nix);
            -- started from the launcher, not by this key
            applemusic = { match = { { class = "apple-music" } }, move = true },
        },
        sysmon = {
            -- the same foot window conf/autostart.lua starts there
            btop = {
                match   = { { class = "btop", title = "btop", workspace = { name = "special:sysmon" } } },
                command = { "foot", "-a", "btop", "-T", "btop", "btop" },
            },
        },
        todo = {
            todoist = { match = { { class = "todoist" } }, command = { "todoist" }, move = true },
        },
    },
}
