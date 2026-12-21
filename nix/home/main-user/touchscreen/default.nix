# nix/home/main-user/touchscreen/default.nix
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

  # Multi-finger swipes and pinches (Hyprland has gestures for touchpads
  # only; one finger at the screen's edges is criticality-shell's), passed
  # to touch_gesture() in
  # programs/hyprland/conf/gestures.lua, which says what each one does. It
  # also tells the shell's on-screen keyboard whether the screen or a
  # hardware keyboard was used last (see below). See touch-gestures.py;
  # `journalctl --user -u touch-gestures` logs what it found, and
  # `touch-gestures --probe` lists the devices it would use. hyprctl comes
  # from the session's PATH: it has to be the running Hyprland's. A hand
  # resting on the screen (a grip at the edge, the pen hand) is left out of
  # the finger counts, by criticality-shell's `touch` settings, which it
  # reads from the shell's shell.json (re-read when that changes) rather
  # than taking them from here: the settings window changes them live.
  touchGestures = pkgs.writeShellApplication {
    name = "touch-gestures";
    text = ''
      exec ${pkgs.python3}/bin/python3 -I ${./touch-gestures.py} "$@"
    '';
  };
in
lib.mkIf (screen != null) {
  home.packages = [ touchGestures ];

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

  # The on-screen keyboard is criticality-shell's (osk in its shell.json),
  # floating over the windows. It comes up by itself when a text field takes
  # focus (the text-input protocol: GTK, Qt 6, Firefox, foot) if the screen
  # was the last thing used: touch-gestures writes "touch" or "keys" to
  # $XDG_RUNTIME_DIR/criticality-input, the file the shell watches. By hand:
  # `crit-shell ipc call osk toggle` (no edge swipe brings it up).
  # No other input method may run beside it (squeekboard, fcitx5, ibus):
  # Wayland gives a seat one.
}
