{
  host,
  liveSource,
  config,
  pkgs,
  ...
}:
let
  # The owner's link into the checkout (edits apply live, no rebuild);
  # anyone else's copy (liveSource in home/main-user/default.nix).
  live = liveSource;

  # Monitor config per host (every laptop's panel is "eDP-1"):
  # monitors/<host>.lua, or default.lua if there isn't one.
  monitors =
    if builtins.pathExists ./monitors/${host}.lua then
      ./monitors/${host}.lua
    else
      ./monitors/default.lua;

  # hypridle listeners per host (timeouts in seconds of no input).
  # Hyprland's config is Lua, so hyprctl dispatch takes a Lua expression.
  dpms = action: "hyprctl dispatch 'hl.dsp.dpms({ action = \"${action}\" })'";
  idleListeners = {
    # Desktop: lock and blank the screens, but keep running (downloads,
    # servers); hibernate once it has been idle for an hour.
    vengeance = [
      {
        timeout = 600;
        on-timeout = "loginctl lock-session; ${dpms "disable"}";
        on-resume = dpms "enable";
      }
      {
        timeout = 3600;
        on-timeout = "systemctl hibernate";
      }
    ];
    # Laptops: lock, dim, then suspend-then-hibernate (the lid's action too,
    # see nixos/roles/laptop.nix).
    laptop = [
      {
        timeout = 800;
        on-timeout = "loginctl lock-session";
      }
      {
        timeout = 1200;
        on-timeout = "brightnessctl -s set 1";
        on-resume = "brightnessctl -r";
      }
      {
        timeout = 1600;
        on-timeout = "systemctl suspend-then-hibernate";
      }
    ];
  };
in
{
  # Hyprland's config: our own Lua (hyprland.lua says what's where), linked
  # out of the store so an edit applies on save. File by file rather than
  # the whole folder: ~/.config/hypr/scheme/ stays a real directory for the
  # Caelestia CLI to write its colours into, and criticality.lua comes from
  # the shell's package (programs.criticality-shell.hyprland).
  xdg.configFile."hypr/hyprland.lua".source = live ./hyprland.lua;
  xdg.configFile."hypr/conf".source = live ./conf;
  xdg.configFile."hypr/monitors.lua".source = live monitors;

  home.packages = with pkgs; [
    cliphist # clipboard history (conf/autostart.lua records, kbClipboard picks)
    hyprpicker # kbColorPicker
  ];

  # Lock before sleep, reliably. The shell locks on logind's Lock signal but
  # takes no delay inhibitor, so the machine can suspend (and systemd
  # freezes user.slice) before the lock surface is up: the desktop shows for
  # a moment on wake. hypridle holds a delay inhibitor, sends `loginctl
  # lock-session`, and with inhibit_sleep = 3 lets sleep go ahead only once
  # Hyprland reports the session locked.
  #
  # Idle timeouts are here too, per host. hypridle honours Wayland idle
  # inhibitors (video, the shell's keep-awake) and D-Bus ScreenSaver
  # inhibits, but not plain music playback.
  services.hypridle = {
    enable = true;
    settings = {
      general = {
        before_sleep_cmd = "loginctl lock-session";
        inhibit_sleep = 3;
      };
      listener = idleListeners.${host} or idleListeners.laptop;
    };
  };
}
