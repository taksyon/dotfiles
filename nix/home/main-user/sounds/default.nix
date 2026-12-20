# nix/home/main-user/sounds/default.nix
{ pkgs, ... }:

let
  # KDE Plasma's Ocean sound theme, plus aliases for the XDG event names it
  # lacks. Ocean has no Inherits line, so libcanberra would play the old
  # freedesktop sound for those (generic "message", window-attention, etc.).
  # This theme inherits Ocean and maps each gap to the closest Ocean sound.
  # Left out on purpose: screen-capture/camera-shutter (Ocean has no shutter),
  # the audio-channel-* speaker-test voices and the phone-* call tones.
  ocean = pkgs.kdePackages.ocean-sound-theme;
  soundTheme = "ocean-plus";
  soundThemePackage = pkgs.runCommand "${soundTheme}-sound-theme" { } ''
    dir=$out/share/sounds/${soundTheme}
    mkdir -p $dir/stereo
    cat > $dir/index.theme <<EOF
    [Sound Theme]
    Name=Ocean+
    Comment=KDE Ocean with the missing freedesktop events filled in
    Inherits=ocean
    Directories=stereo

    [stereo]
    OutputProfile=stereo
    EOF
    alias() { ln -s ${ocean}/share/sounds/ocean/stereo/$2.oga $dir/stereo/$1.oga; }
    alias message                          message-new-instant
    alias window-attention                 message-attention
    alias window-question                  dialog-question
    alias complete                         completion-success
    alias suspend-error                    dialog-error
    alias network-connectivity-established device-added
    alias network-connectivity-lost        device-removed
    # fail the build if an Ocean update renames a file
    for f in $dir/stereo/*; do test -e "$f"; done
  '';

  # `event-sound <id>` plays one event (power-plug, audio-volume-change...)
  # from the theme above, unless criticality-shell is playing its own
  # sounds instead. Hyprland and Caelestia never play theme sounds
  # themselves, so the volume keys (hypr-user.lua) and the event-sounds
  # service below call this. Looks the file up directly rather than through
  # libcanberra, which needs a GTK display and ignores the theme outside GTK.
  eventSound = pkgs.writeShellApplication {
    name = "event-sound";
    runtimeInputs = [ pkgs.pipewire ];
    text = ''
      # criticality-shell has the floor (sounds.source = "shell" in its
      # shell.json) while the one that wrote this is still running
      floor="''${XDG_RUNTIME_DIR:-/nonexistent}/criticality-sounds"
      if [ -r "$floor" ] && read -r who pid < "$floor" && [ "$who" = shell ] && kill -0 "$pid" 2>/dev/null; then
        exit 0
      fi
      for dir in ${soundThemePackage}/share/sounds/${soundTheme}/stereo \
                 ${ocean}/share/sounds/ocean/stereo; do
        if [ -e "$dir/$1.oga" ]; then
          exec pw-play --media-role event "$dir/$1.oga"
        fi
      done
      echo "event-sound: no sound for '$1'" >&2
      exit 1
    '';
  };

  # Charger, battery and USB sounds (see event-sounds.py)
  eventSounds =
    let
      python = pkgs.python3.withPackages (ps: [ ps.pygobject3 ]);
    in
    pkgs.writeShellScriptBin "event-sounds" ''
      export GI_TYPELIB_PATH=${pkgs.glib.out}/lib/girepository-1.0:${pkgs.libgudev}/lib/girepository-1.0
      exec ${python}/bin/python3 ${./event-sounds.py} ${eventSound}/bin/event-sound
    '';
in
{
  gtk = {
    # XDG sound theme for event sounds (libcanberra / GTK); see dconf below
    gtk3.extraConfig.gtk-sound-theme-name = soundTheme;
    gtk4.extraConfig.gtk-sound-theme-name = soundTheme;
  };

  dconf.settings."org/gnome/desktop/sound" = {
    theme-name = soundTheme;
    # event-sounds is left alone: criticality-shell turns it off while its
    # own sounds have the floor (sounds.source)
  };

  # KDE Plasma's sound theme, in place of the stock freedesktop one
  home.packages = [
    ocean
    soundThemePackage
    eventSound
  ];

  systemd.user.services.event-sounds = {
    Unit = {
      Description = "Sounds for charger, battery and USB events";
      PartOf = [ "graphical-session.target" ];
      After = [
        "graphical-session.target"
        "pipewire.service"
      ];
    };
    Service = {
      ExecStart = "${eventSounds}/bin/event-sounds";
      Restart = "on-failure";
      RestartSec = 5;
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };
}
