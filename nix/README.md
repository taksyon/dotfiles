<!-- nix/README.md -->
# NixOS configuration

One flake for all my machines: NixOS for the system, home-manager for my
user, and Hyprland with [criticality-shell](https://github.com/taksyon/criticality-shell)
(`pkgs/criticality-shell`) as the desktop.

## Hosts

| Host         | Machine                                         | Role                    |
| ------------ | ----------------------------------------------- | ----------------------- |
| `legion7a`   | Lenovo Legion 7a Gen 11 (AMD + RTX 5070 laptop) | laptop                  |
| `yoga9i` | Lenovo Yoga 9i (Intel Lunar Lake)               | laptop, fingerprint     |
| `vengeance`  | Corsair Vengeance desktop (NVIDIA)              | desktop                 |

## Usage

The flake lives in `nix/` of the [dotfiles repo](..), cloned to `~/.dotfiles`.

```sh
sudo nixos-rebuild switch --flake ~/.dotfiles/nix#legion7a   # build + switch
nixos-rebuild build --flake ~/.dotfiles/nix#legion7a         # build only
scripts/nix-update.sh                                        # update flake inputs
nix fmt                                                      # format (nixfmt)
```

Nix only sees files git knows about: `git add` new files before rebuilding.

## settings.json

The values that are mine rather than the machine's live in
[`settings.json`](settings.json), so you can make the flake yours without
going through the modules. Every NixOS and home-manager module gets them as
the `settings` argument.

| Key | Example | What it sets |
| --- | --- | --- |
| `user.name` | `"dylan"` | Your login name: the user account, its home (`/home/<name>`) and the home-manager user. |
| `user.description` | `"Dylan"` | The account's full name, shown on the login screen. |
| `git.name`, `git.email` | `"dylan"` | Your git identity (`programs.git`). |
| `user.sshKeys` | `["ssh-ed25519 AAAA… laptop"]` | Public keys that may log in to your account over SSH (which is reachable over Tailscale only). One per machine you log in from: the line in its `~/.ssh/id_ed25519.pub`. With any listed, password login over SSH is off; with none, it stays on. |
| `otherUsers` | `[{ "name": "alex" }]` | Friends and family on the same machines: see [Other users](#other-users). |
| `dotfiles` | `".dotfiles"` | Where this repo is cloned, relative to your home. Live configs are symlinked into it, and the flake must be at `<dotfiles>/nix`. |
| `timeZone` | `"America/New_York"` | `time.timeZone`; `timedatectl list-timezones` lists them. |
| `locale` | `"en_US.UTF-8"` | The system language and every `LC_*` except time. |
| `timeLocale` | `"C.UTF-8"` | `LC_TIME`. `C.UTF-8` gives a 24-hour clock; use your `locale` for its own. |
| `consoleKeyMap` | `"us"` | The keyboard layout on the text console (`console.keyMap`). Hyprland's is in `programs/hyprland/conf/input.lua`. |
| `monitors` | `{ "<host>": [ { "output": "DP-3", ... } ] }` | Each machine's screens, for Hyprland and the login screen: see [Monitors](#monitors). |

(`_help` is only a pointer to this table; JSON has no comments.)

### Other users

Everyone gets the same desktop: add a person to `otherUsers` and rebuild.

```json
"otherUsers": [
  { "name": "alex", "description": "Alex" },
  { "name": "sam", "admin": true, "git": { "name": "Sam", "email": "sam@example.com" } }
]
```

| Key | Default | What it does |
| --- | --- | --- |
| `name` | (needed) | Their login name and home, `/home/<name>`. |
| `description` | the name | Their full name, shown on the login screen. |
| `admin` | `false` | `true` puts them in `wheel`, for sudo. |
| `git` | none | Their git identity, `{ "name", "email" }`. |

Each gets the whole home-manager config in `home/main-user` (Hyprland, the
shell, apps, theme) as their own. What only makes sense for the owner (the
`user` above, whose checkout this is) stays theirs: the live links into the
checkout (everyone else gets a copy made at rebuild, so the owner's edits
reach them on the next one), the `dots` and `aliases` shortcuts, and
Claude's memory. For anything of a person's own, copy
`home/other-users/example.nix` to `home/other-users/<name>.nix` (and
`git add` it): it's imported for them alone, on top of the rest.

The repo sets no passwords: after the rebuild that adds someone, give them
one with `sudo passwd <name>`.

### Monitors

`monitors` lists each machine's screens under its host name. An entry is
Hyprland's `hl.monitor` table as is (`output`, `mode`, `position`, `scale`,
`vrr`, `cm`, `transform`, ...), plus `"primary": true` on the screen in front
of you and `"touch": true` on a touchscreen (see [Touchscreen](#touchscreen)):

```json
"monitors": {
  "vengeance": [
    { "output": "DP-3", "mode": "3840x2160@240", "position": "0x0", "scale": 1.6, "vrr": 0, "primary": true },
    { "output": "DP-2", "mode": "3840x2160@240", "position": "0x1350", "scale": 1.6, "vrr": 0 }
  ]
}
```

Output names are the connectors (`hyprctl monitors`). Positions are in
scaled pixels: a 3840x2160 screen at scale 1.6 is 2400x1350, so here DP-2
sits right below DP-3.

- **Hyprland** gets them as `~/.config/hypr/screens.lua`. With more than one
  screen, each gets its own group of 10 workspaces in the order listed
  (1-10, 11-20, ...). The rest of a host's monitor config (XWayland DPI,
  quirks) stays in `programs/hyprland/monitors/<host>.lua`.
- **The login screen** (SDDM in KWin) gets the same layout: before it
  starts, `nixos/desktop/greeter-monitors.nix` writes KWin's
  `/var/lib/sddm/.config/kwinoutputconfig.json` from them, so KWin can't
  keep a stale layout of its own. The Criticality theme puts the login
  console on the primary screen (the first one if none is marked) and the
  plant board on the others.

A host without an entry gets Hyprland's catch-all (preferred mode, placed
automatically, scale 1) and KWin's own layout at login.

### Touchscreen

Marking a screen `"touch": true` in `monitors` switches on, for that host
(`home/main-user/touchscreen`):

- **The touchscreen and pen bound to that screen**, so touches don't land on
  an external monitor that has focus.
- **Gestures.** Hyprland has them for touchpads only, so the
  `touch-gestures` user service reads the touchscreen and reports to
  `touch_gesture()` in `programs/hyprland/conf/gestures.lua`, where the
  actions are (edit that table to change them; it applies on save):

  | Gesture | Does |
  | --- | --- |
  | 3 fingers ← → | next / previous workspace; the special workspaces while one is open |
  | 3 fingers ↑ | toggle the scratchpad, or close the open special workspace |
  | 3 fingers ↓ | frozen region screenshot to the clipboard |
  | 3 fingers pinch | fullscreen |
  | 4 fingers ← → | carry the window to the next / previous workspace |
  | 4 fingers pinch / spread | close the window / tool rack |
  | 1 finger in from the top, left, right edge | dashboard, launcher, event log |
  | 1 finger in from the bottom edge | on-screen keyboard |

  Directions follow the screen's rotation. One and two fingers are left to
  the apps. The touches of a gesture still reach the window under them:
  only the compositor could hold them back.
- **The on-screen keyboard's cue.** criticality-shell's keyboard (`osk` in
  its `shell.json`) floats over the windows and opens when a text field
  takes focus after a tap on the screen; it stays away once a hardware key
  is pressed. `touch-gestures` tells it which was used last, through
  `$XDG_RUNTIME_DIR/criticality-input`. Apps have to ask for it (the Wayland
  text-input protocol: GTK, Qt 6, Firefox, foot); for those that don't
  (XWayland, some Electron apps) swipe up from the bottom edge, or run
  `crit-shell ipc call osk toggle`. Drag its header, or two fingers on the
  keys, to move it.

`touch-gestures --probe` lists the devices it uses, and
`journalctl --user -u touch-gestures` what it found at start. Distances are
tunable with `TOUCH_SWIPE_MM` and `TOUCH_EDGE_MM` (see `touch-gestures.py`).

### Streaming with Moonlight

`vengeance` and `legion7a` run Sunshine (`nixos/apps/sunshine.nix`), over
Tailscale only: in Moonlight, add the host's Tailscale address. Turn on
Moonlight's "Capture system keyboard shortcuts" and the Super keybinds act
on the machine streamed, and so do the touchpad's 3- and 4-finger gestures.
`Ctrl+Alt+Shift+K` in a stream switches that off and on.

Moonlight has no gestures of its own, so they cross as pairs of F13-F24,
which `conf/gestures.lua` (section 5) sends on one machine and binds on the
other: both need the same version of it. They fire once, or in steps, and
don't follow the fingers. Super with 3 fingers and the gaps aren't passed on;
the magnifier and the brightness stay on the machine you're at.

### Using this flake yourself

1. Clone the repo to `~/.dotfiles` (or anywhere, and set `dotfiles`), with
   its submodules: `git clone --recurse-submodules`.
2. Fill in `settings.json`.
3. Add your machine: copy a folder in `hosts/` to `hosts/<hostname>/`, put
   your own `hardware-configuration.nix` in it
   (`nixos-generate-config --show-hardware-config`), and trim `default.nix`
   and `hardware.nix` to your hardware. Every folder in `hosts/` becomes a
   configuration of that name; no list to edit. Delete the ones you don't
   use.
4. `sudo nixos-rebuild switch --flake ~/.dotfiles/nix#<hostname>`.

The desktop's own settings are files of their own: the shell's in
`home/main-user/programs/criticality-shell/shell.json` (every key listed, with
`config.md` beside it), Hyprland's in `home/main-user/programs/hyprland/`
(apps, looks and every key in `conf/vars.lua`). The `home/main-user` folder
is the home-manager config for whoever `user.name` is; it needn't be renamed.

## Layout

```
nix/
├── flake.nix            inputs, and mkHost: one nixosConfiguration per hosts/ folder
├── settings.json        your user, git identity, time zone, locale, screens (see above)
├── hosts/<name>/        one folder per machine, named after its hostname
│   ├── default.nix      picks a role, plus host-only settings
│   ├── hardware.nix     GPU, firmware, kernel bits for this machine
│   └── hardware-configuration.nix   generated by nixos-generate-config
├── nixos/               system modules
│   ├── roles/           base (every host), graphical, laptop, desktop
│   ├── system/          boot, nix settings, users, fonts, system packages
│   ├── desktop/         Hyprland + SDDM, Thunar, Firefox policies, audio, keyring, OpenRGB
│   ├── services/        networking (Tailscale), i2p, netmon, Dashy dashboard
│   ├── hardware/        fingerprint, printing, fwupd, upower
│   └── apps/            gaming, virtualisation
├── home/main-user/      home-manager config for every user in settings.json
│   ├── default.nix      imports, plus the livePath/liveSource helpers (see below)
│   ├── *.nix            git, shell, packages, theme, night light
│   └── programs/        one module per app; app folders hold their config files
│       ├── hyprland/    Hyprland's Lua config (hyprland.lua, conf/, monitors/)
│       ├── criticality-shell/   the shell's shell.json and config.md
│       ├── app-colours/ colours for GTK and Qt programs (fixed; the shell's over them)
│       ├── neovim/      LazyVim config in nvim/
│       ├── firefox/     userChrome.css and the autoscale helper
│       ├── btop/
│       └── vscode.nix, zathura.nix, tor-browser.nix, i2p-browser.nix
├── home/other-users/    one user's own additions: <name>.nix (example.nix to copy)
├── pkgs/                overlay with my own packages (brightnessctl wrapper, sweet-cursors)
└── scripts/             helper scripts
```

### How the pieces fit

- **Roles.** `flake.nix` gives every host `nixos/roles/base.nix` and sets
  its hostname. Each host imports one of `laptop.nix` or `desktop.nix`;
  both pull in `graphical.nix`, which brings in the desktop modules.
- **Adding a host.** Create `hosts/<name>/` with `default.nix` and
  `hardware-configuration.nix`. `flake.nix` builds one configuration per
  folder there.
- **Live configs.** Some files are symlinked into the checkout rather than
  copied into the Nix store, so edits apply without a rebuild: the
  Hyprland Lua, `shell.json` and the Neovim config. Modules do this with
  `config.lib.file.mkOutOfStoreSymlink (livePath ./file)`; `livePath`
  fails the build if the file doesn't exist. It assumes the flake is at
  `~/<dotfiles>/nix`, from `settings.json` (`flakeDir` in
  `home/main-user/default.nix`). Only the owner's are live: the same
  modules use `liveSource ./file`, which is that link for the owner and a
  copy in the store for [other users](#other-users).
- **Per-host monitors.** The screens are in `settings.json`
  ([Monitors](#monitors)), for Hyprland and the login screen alike; the
  rest of a host's monitor config is `programs/hyprland/monitors/<host>.lua`,
  falling back to `default.lua`.
- **Hyprland and the shell.** The Hyprland config is ours, so it's edited
  in place: no override files. The shell's part (its keybinds, layer
  rules, starting it) comes with the shell as `criticality.lua`, which
  `conf/keybinds.lua` loads with `require("criticality").setup({ keys = ... })`.
- **Own options** live under `local.*` (`local.netmon`, `local.dashy`,
  `local.firefox`).
