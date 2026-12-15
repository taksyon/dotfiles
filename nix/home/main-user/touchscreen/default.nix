{
  host,
  settings,
  lib,
  pkgs,
  ...
}:

# Touchscreen: gestures and an on-screen keyboard, on hosts that have one.
# A host has one when a screen in settings.json's `monitors.<host>` is marked
# `"touch": true` (hyprland.lua binds the touchscreen and pen to that screen).
let
  screen = lib.findFirst (s: s.touch or false) null (settings.monitors.${host} or [ ]);

  # Multi-finger swipes and pinches, and one-finger swipes in from an edge
  # (Hyprland has gestures for touchpads only), passed to touch_gesture() in
  # programs/hyprland/conf/gestures.lua, which says what each one does. It
  # also tells squeekboard, below, whether the screen or a hardware keyboard
  # was used last. See touch-gestures.py; `journalctl --user -u
  # touch-gestures` logs what it found, and `touch-gestures --probe` lists
  # the devices it would use. hyprctl comes from the session's PATH: it has
  # to be the running Hyprland's.
  touchGestures = pkgs.writeShellApplication {
    name = "touch-gestures";
    runtimeInputs = [ pkgs.dconf ];
    text = ''
      exec ${pkgs.python3}/bin/python3 -I ${./touch-gestures.py} "$@"
    '';
  };

  # `osk [toggle|show|hide]`: the on-screen keyboard by hand, for a text
  # field that doesn't ask for it (XWayland apps, some Electron ones). The
  # one-finger swipe up from the bottom edge runs `osk toggle`. A keyboard
  # opened this way stays until it's toggled away or a text field gains or
  # loses focus.
  osk = pkgs.writeShellApplication {
    name = "osk";
    runtimeInputs = [ pkgs.systemd ];
    text = ''
      osk=(sm.puri.OSK0 /sm/puri/OSK0 sm.puri.OSK0)
      case "''${1:-toggle}" in
        show) want=true ;;
        hide) want=false ;;
        toggle)
          if [ "$(busctl --user get-property "''${osk[@]}" Visible)" = "b true" ]; then
            want=false
          else
            want=true
          fi
          ;;
        *)
          echo "usage: osk [toggle|show|hide]" >&2
          exit 2
          ;;
      esac
      busctl --user call "''${osk[@]}" SetVisible b "$want"
    '';
  };
in
lib.mkIf (screen != null) {
  home.packages = [
    touchGestures
    osk
  ];

  systemd.user.services.touch-gestures = {
    Unit = {
      Description = "Touchscreen gestures and the on-screen keyboard's cue";
      PartOf = [ "graphical-session.target" ];
      After = [ "graphical-session.target" ];
    };
    Service = {
      ExecStart = "${touchGestures}/bin/touch-gestures";
      Environment = [ "TOUCH_OUTPUT=${screen.output}" ];
      Restart = "on-failure";
      RestartSec = 5;
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };

  # The on-screen keyboard. It opens by itself when a text field takes focus
  # (the text-input protocol: GTK, Qt 6, Firefox, foot), but only while the
  # GNOME setting screen-keyboard-enabled is on, which touch-gestures
  # switches: on with a tap on the screen, off with a key on a hardware
  # keyboard. So it comes up for a field you touch and stays away while you
  # type.
  systemd.user.services.squeekboard = {
    Unit = {
      Description = "On-screen keyboard";
      PartOf = [ "graphical-session.target" ];
      After = [ "graphical-session.target" ];
    };
    Service = {
      ExecStart = "${pkgs.squeekboard}/bin/squeekboard";
      # its dark stylesheet, whatever the GTK theme
      Environment = [ "GTK_THEME=Adwaita:dark" ];
      Restart = "on-failure";
      RestartSec = 5;
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };
}
