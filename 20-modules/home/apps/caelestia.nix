{
  host,
  inputs,
  config,
  lib,
  ...
}:
let
  src = "${inputs.self}/30-home/dylan/source";

  # isYoga9Intel = host == "yoga9intel";
  # isVengeance = host == "vengeance";

  hyprVars = "${src}/caelestia/hypr-vars.lua";
  /*
    if isYoga9Intel then
       "${src}/caelestia/yoga9intel-vars.hl"
     else if isVengeance then
       "${src}/caelestia/vengeance-vars.hl"
     else
       "${src}/caelestia/hypr-vars.hl";
  */
  hyprUser = "${src}/caelestia/hypr-user.lua";
  /*
    if isYoga9Intel then
       "${src}/caelestia/hypr-user.lua"
     else if isVengeance then
       "${src}/caelestia/vengeance-user.hl"
     else
       "${src}/caelestia/hypr-user.lua";
  */
in

{
  programs.caelestia = {
    enable = true;

    systemd = {
      enable = false;
      target = "graphical-session.target";
      environment = [ ];
    };

    settings = {
      appearance = {
        padding.scale = 1;
        rounding.scale = 1;
        spacing.scale = 1;
        transparency = {
          enabled = true;
          base = 0.85;
          layers = 0.4;
        };
        font = {
          clock = "Hack Nerd Font";
          workspaces = "Hack Nerd Font";
          mono.family = "Hack Nerd Font";
        };
      };

      bar = {
        clock.showIcon = false;
        statusIcons = [
          {
            id = "lockStatus";
            enabled = true;
          }
          {
            id = "audio";
            enabled = true;
          }

          {
            id = "bluetooth";
            enabled = true;
          }
          {
            id = "network";
            enabled = true;
          }
          {
            id = "battery";
            enabled = true;
          }
        ];
      };

      general = {
        idle = {
          inhibitWhenAudio = true;

          timeouts = [
            {
              timeout = 800;
              idleAction = "lock";
              inhibitWhenAudio = true;
            }
            {
              timeout = 1200;
              idleAction = "brightnessctl set 1";
              returnAction = "brightnessctl set 80%";
            }
            {
              timeout = 1600;
              idleAction = [
                "systemctl"
                "suspend-then-hibernate"
              ];
            }
          ];
        };
      };

      paths.wallpaperDir = "~/Pictures/Wallpapers";
    };

    cli = {
      enable = true;
      settings.theme = {
        enableBtop = false;
        enableDiscord = true;
        enableHypr = true;
        enableTerm = true;
        enableGtk = true;
        enableQt = true;
      };
    };
  };

  xdg.configFile."caelestia/hypr-user.lua".source = hyprUser;
  xdg.configFile."caelestia/hypr-vars.lua".source = hyprVars;
}
