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
| `otherUsers` | `[{ "name": "alex" }]` | Friends and family on the same machines: see [Other users](#other-users). |
| `dotfiles` | `".dotfiles"` | Where this repo is cloned, relative to your home. Live configs are symlinked into it, and the flake must be at `<dotfiles>/nix`. |
| `timeZone` | `"America/New_York"` | `time.timeZone`; `timedatectl list-timezones` lists them. |
| `locale` | `"en_US.UTF-8"` | The system language and every `LC_*` except time. |
| `timeLocale` | `"C.UTF-8"` | `LC_TIME`. `C.UTF-8` gives a 24-hour clock; use your `locale` for its own. |
| `consoleKeyMap` | `"us"` | The keyboard layout on the text console (`console.keyMap`). Hyprland's is in `programs/hyprland/conf/input.lua`. |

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
├── settings.json        your user, git identity, time zone, locale (see above)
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
│   └── apps/            gaming, VR, virtualisation
├── home/main-user/      home-manager config for every user in settings.json
│   ├── default.nix      imports, plus the livePath/liveSource helpers (see below)
│   ├── *.nix            git, shell, packages, theme, night light
│   └── programs/        one module per app; app folders hold their config files
│       ├── hyprland/    Hyprland's Lua config (hyprland.lua, conf/, monitors/), hypridle
│       ├── criticality-shell/   the shell's shell.json and config.md
│       ├── caelestia/   the Caelestia CLI (GTK/Qt/terminal colours) and its colour schemes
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
- **Per-host Hyprland monitors.** `programs/hyprland/monitors/<host>.lua`,
  falling back to `default.lua`.
- **Hyprland and the shell.** The Hyprland config is ours, so it's edited
  in place: no override files. The shell's part (its keybinds, layer
  rules, starting it) comes with the shell as `criticality.lua`, which
  `conf/keybinds.lua` loads with `require("criticality").setup({ keys = ... })`.
- **Own options** live under `local.*` (`local.netmon`, `local.dashy`,
  `local.firefox`).
