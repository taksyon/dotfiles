-- nix/home/main-user/programs/hyprland/conf/rules.lua
-- Window, workspace and layer rules. Most of these are Caelestia's (its
-- hypr/hyprland/rules.lua, and the resizer from execs.lua), plus our own at
-- the end.

local vars = require("conf.vars")
local fn   = require("conf.lib")

-- Tags an array of window matches. If `field` is given, matches should be an
-- array of strings. Otherwise, it should be an array of tables.
local function tagged_rule(tag, matches, field)
    for _, match in ipairs(matches) do
        if field then
            local m = {}
            m[field] = match
            match = m
        end
        hl.window_rule({ match = match, tag = "+" .. tag })
    end
end

local function create_tag(tag, rules)
    local rule = { match = { tag = tag } }
    for k, v in pairs(rules) do
        rule[k] = v
    end
    hl.window_rule(rule)
end

local opaque_tag            = "opaque"
local float_tag             = "float"
local float_60_70_tag       = "float_60_70"
local float_70_80_tag       = "float_70_80"
local float_50_60_tag       = "float_50_60"
local game_tag              = "game"
local xwl_popup_tag         = "xwl_popup"
local system_monitor_tag    = "system_monitor"
local music_player_tag      = "music_player"
local communication_app_tag = "communication_app"
local todo_app_tag          = "todo_app"


----------------------
---- Window rules ----
----------------------

-- Default opacity for every window except fullscreen ones
hl.window_rule({ match = { fullscreen = false }, opacity = vars.windowOpacity .. " override" })

-- Centre floating windows, except XWayland ones (XWayland popups count as windows)
hl.window_rule({ match = { float = true, xwayland = false }, center = true })

-- Picture in picture (moved and sized by the resizer below)
hl.window_rule({
    match             = { title = "Picture(-| )in(-| )[Pp]icture" },
    move              = "(monitor_w*0.98-window_w) (monitor_h*0.97-window_h)", -- so the window doesn't jump so much
    pin               = true,
    float             = true,
    keep_aspect_ratio = true,
})


----------------------
---- Tagged rules ----
----------------------

-- Opaque apps
tagged_rule(opaque_tag, {
    "foot",                          -- Terminal
    "equibop",                       -- Discord client
    "org.quickshell",                -- Quickshell
    "feh|imv|swappy",                -- Image viewers
    "krita|gimp|inkscape|darktable", -- Image editors
    "resolve|kdenlive|shotcut",      -- Video editors
    "blender|godot",                 -- 3D editors
}, "class")

-- Floating apps
tagged_rule(float_tag, {
    "guifetch",                           -- System info
    "yad|zenity",                         -- Dialogs
    "wev",                                -- Input detector
    "org.gnome.FileRoller|file-roller",   -- Archive manager
    "blueman-manager",                    -- Bluetooth GUI
    "com.github.GradienceTeam.Gradience", -- GTK themer (deprecated)
    "feh|imv|swappy",                     -- Image viewers
    "org.quickshell",                     -- Quickshell
}, "class")
tagged_rule(float_tag, {
    "File (Operation|Upload)( Progress)?", -- File manager progress (upload, move, copy...)
    ".* Properties",                       -- File properties
    'Rename ".*"',                         -- File renaming
}, "title")

-- Sized floaters: 60% x 70%
tagged_rule(float_60_70_tag, {
    "(Select|Open)( a)? (File|Folder)(s)?", -- File dialogs
    "Save As",                              -- Save dialogs
    "Library",
}, "title")
tagged_rule(float_60_70_tag, {
    { title = "(Save|Export) Image", class = "gimp" },  -- GIMP export/save
    { title = "Blender File View", class = "blender" }, -- Blender file dialogs
})
tagged_rule(float_60_70_tag, {
    "org.pulseaudio.pavucontrol|com.saivert.pwvucontrol", -- Audio control
    "yad-icon-browser",                                   -- GTK icon browser
}, "class")

-- 70% x 80%
tagged_rule(float_70_80_tag, {
    "org.gnome.Settings", -- System settings
}, "class")

-- 50% x 60%
tagged_rule(float_50_60_tag, {
    "nwg-look",              -- GTK theme manager
    "system-config-printer", -- Printer config
}, "class")

-- Games
tagged_rule(game_tag, {
    "steam_app_[0-9]+",  -- Steam games
    "steam_app_default", -- Lutris games
    "gamescope",         -- Gamescope
}, "class")

-- XWayland popups
tagged_rule(xwl_popup_tag, {
    { xwayland = true, title = "win[0-9]+" },
    { xwayland = true, title = "",         class = "", initial_title = "", initial_class = "" },
})

-- Special workspaces' apps (vars.specialApps starts them)
tagged_rule(system_monitor_tag, { "btop" }, "class")
tagged_rule(music_player_tag, {
    "feishin|Supersonic|Plexamp",                                  -- Self hosted
    "Spotify",                                                     -- Spotify
    "Cider",                                                       -- Apple music
    "com.github.th-ch.youtube-music|com-maxrave-simpmusic-MainKt", -- YouTube music
}, "class")
tagged_rule(music_player_tag, {
    "Spotify|Spotify Free", -- Spotify on Wayland has no class
}, "initial_title")
tagged_rule(communication_app_tag, {
    "discord|equibop|vesktop", -- Discord clients
    "whatsapp",                -- Whatsapp
}, "class")
tagged_rule(todo_app_tag, {
    "todoist",
}, "class")


-----------------------
---- Per app rules ----
-----------------------

-- Steam
tagged_rule(float_tag, { { class = "steam", title = "Friends List" } })
tagged_rule(xwl_popup_tag, { { class = "steam", title = "" } })

-- Ueberzugpp
hl.window_rule({ match = { class = "ueberzugpp_.*" }, float = true, no_initial_focus = true })

-- Autodesk Fusion 360
hl.window_rule({ match = { class = "fusion360.exe", title = "Fusion360|(Marking Menu)" }, no_blur = true })

-- Minecraft launcher consoles
tagged_rule(float_tag, {
    { class = "com-atlauncher-App", title = "ATLauncher Console" },
    { class = "PandoraLauncher",    title = "Minecraft Game Output" },
})

-- satty (criticality-shell's screenshot editor, from the preview's EDIT key):
-- float it, centred and big enough to draw on
hl.window_rule({
    match = { class = "^(com\\.gabm\\.satty)$" },
    float = true,
    size  = "(monitor_w*0.7) (monitor_h*0.75)",
})

-- Don't go idle (lock, screens off, sleep: the shell's idle timeouts) while visual media is
-- up. The game tag already inhibits for Steam, Lutris and gamescope games,
-- and Firefox/mpv inhibit on their own while video plays. Here: any
-- fullscreen window (fullscreen video, games launched some other way), and
-- games that sometimes run windowed. All "always", so they can't clash with
-- the game tag's. fullscreen_state_internal = 2 is real fullscreen only:
-- `fullscreen = true` also matches maximized windows, so a maximized
-- terminal would never lock.
hl.window_rule({
    match        = { fullscreen_state_internal = 2 },
    idle_inhibit = "always",
})
hl.window_rule({
    match        = { class = "(?i)(minecraft.*|starcitizen\\.exe)" },
    idle_inhibit = "always",
})


-------------------------
---- Tag definitions ----
-------------------------
-- These have to come after every rule that tags (Hyprland applies rules in order)

create_tag(opaque_tag, { opaque = true })
create_tag(float_tag, { float = true })
create_tag(float_50_60_tag, { float = true, size = "(monitor_w*0.5) (monitor_h*0.6)", center = true })
create_tag(float_60_70_tag, { float = true, size = "(monitor_w*0.6) (monitor_h*0.7)", center = true })
create_tag(float_70_80_tag, { float = true, size = "(monitor_w*0.7) (monitor_h*0.8)", center = true })
create_tag(game_tag, { opaque = true, immediate = true, idle_inhibit = "always" })
create_tag(xwl_popup_tag, {
    no_dim    = true,
    no_shadow = true,
    no_blur   = true,
    opaque    = true,
    rounding  = math.min(10, vars.windowRounding), -- popups are small: limit the rounding
})
create_tag(system_monitor_tag, { workspace = "special:sysmon" })
create_tag(music_player_tag, { workspace = "special:music" })
create_tag(communication_app_tag, { workspace = "special:communication" })
create_tag(todo_app_tag, { workspace = "special:todo" })


-------------------------
---- Workspace rules ----
-------------------------

-- Persistent workspaces 1-10
for i = 1, 10 do
    hl.workspace_rule({ workspace = tostring(i), persistent = true })
end

-- More room round a window that's alone on its workspace
hl.workspace_rule({ workspace = "w[tv1]s[false]", gaps_out = vars.singleWindowGapsOut })
hl.workspace_rule({ workspace = "f[1]s[false]", gaps_out = vars.singleWindowGapsOut })


---------------------
---- Layer rules ----
---------------------
-- (criticality-shell's own are in criticality.lua, from conf/keybinds.lua)

hl.layer_rule({ match = { namespace = "hyprpicker" }, animation = "fade" })                 -- Colour picker
hl.layer_rule({ match = { namespace = "logout_dialog" }, animation = "fade" })              -- wlogout
hl.layer_rule({ match = { namespace = "selection" }, animation = "fade" })                  -- slurp
hl.layer_rule({ match = { namespace = "wayfreeze" }, animation = "fade" })                  -- wayfreeze
hl.layer_rule({ match = { namespace = "launcher" }, animation = "popin 80%", blur = true }) -- fuzzel


-------------------
---- Resizer ------
-------------------
-- Sizes and places windows the rules above can't: ones whose class or title
-- arrives after they open, and the sized-float tags ("window rules are
-- unreliable" for those, says Caelestia).

local function apply_resizer_rules(win)
    local match_str = function(pattern, field, exact)
        return function(w)
            return w[field] and string.find(w[field], pattern, 1, exact)
        end
    end
    local match_title = function(pattern, exact) return match_str(pattern, "title", exact) end
    local match_class = function(pattern, exact) return match_str(pattern, "class", exact) end

    local match_tag = function(tag)
        return function(w)
            for _, t in ipairs(w.tags) do
                if t == tag or t == tag .. "*" then
                    return true
                end
            end
            return false
        end
    end

    local float_center = {
        hl.dsp.window.float({ action = "on", window = win }),
        hl.dsp.window.center({ window = win }),
    }
    local pip_actions = fn.move_actions(win) or {}

    -- Bitwarden
    fn.resizer(win, match_class("Bitwarden", true), 20, 54, float_center)                                                -- Native app
    fn.resizer(win, match_title("^Extension: %(Bitwarden Password Manager%) %- Bitwarden", false), 20, 54, float_center) -- Firefox
    fn.resizer(win, match_class("nngceckbapebfimnlniiiahkandclblb", true), 20, 54, float_center)                         -- Chromium

    -- Picture in picture
    fn.resizer(win, match_title("^Picture[- ]in[- ][Pp]icture$", false), 0, 0, pip_actions)

    -- The sized-float tags
    fn.resizer(win, match_tag(float_60_70_tag), 60, 70, float_center)
    fn.resizer(win, match_tag(float_70_80_tag), 70, 80, float_center)
    fn.resizer(win, match_tag(float_50_60_tag), 50, 60, float_center)
end

hl.on("window.class", apply_resizer_rules)
hl.on("window.title", apply_resizer_rules)
hl.on("window.open", apply_resizer_rules)

-- A window's tags can change without any of those: catch it on rule updates
local lastTags = {}

local function tag_key(tags)
    local copy = {}
    for _, tag in ipairs(tags) do
        copy[#copy + 1] = tag:gsub("%*$", "")
    end
    table.sort(copy)
    return table.concat(copy, "\0")
end

hl.on("window.update_rules", function(win)
    local id = win.stable_id
    local key = tag_key(win.tags)
    if lastTags[id] == key then
        return
    end
    lastTags[id] = key
    apply_resizer_rules(win)
end)

hl.on("window.close", function(win)
    lastTags[win.stable_id] = nil
end)


-----------------------
---- Tor Browser ------
-----------------------
-- Float any Tor Browser window opened while another already exists (site
-- popups, window.open, etc.), so it keeps the size it asked for instead of
-- being tiled and resizing the main window (letterboxing/fingerprinting).
-- The first window still tiles.

local function is_tor_browser(win)
    local class = (win and win.class or ""):lower():gsub("[%s%-_]", "")
    return class == "torbrowser"
end

local tor_windows = {}
hl.on("window.open", function(win)
    if not is_tor_browser(win) then return end
    if next(tor_windows) ~= nil then
        hl.dispatch(hl.dsp.window.float({ action = "on", window = win }))
        hl.dispatch(hl.dsp.window.center({ window = win }))
    end
    tor_windows[win.stable_id] = true
end)
hl.on("window.close", function(win)
    if win then tor_windows[win.stable_id] = nil end
end)
