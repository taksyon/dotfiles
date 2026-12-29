# nix/home/main-user/theme.nix
{ lib, pkgs, ... }:

let
  # What GTK programs start out with. Not set through `gtk.theme` and
  # `dconf.settings`: Home Manager writes those anew at every boot and
  # rebuild, over whatever is there, and criticality-shell changes the dconf
  # keys with its scheme (colours.apps, programs/app-colours). So they are
  # in the settings.ini files, which dconf wins over (what is left for X11
  # programs, and for one that can't reach dconf), and put in dconf only
  # where it has none.
  theme = "adw-gtk3-dark";
  icons = "Papirus-Dark";
in
{

  # Cursor for everything outside Hyprland's own env vars: writes
  # ~/.icons/default/index.theme, Xcursor.* in Xresources (XWayland apps
  # like Steam read these) and the GTK cursor settings. Same slim package
  # as the system one (pkgs/sweet-cursors.nix: just the cursors out of
  # sweet-nova); name/size must match cursorTheme/cursorSize in hypr-vars.lua.
  home.pointerCursor = {
    enable = true;
    name = "Sweet-cursors";
    size = 24;
    package = pkgs.sweet-cursors;
    x11.enable = true;
    gtk.enable = true;
  };

  gtk = {
    enable = true;

    font = {
      name = "Rubik";
      size = 16;
    };
    # The colours laid over the theme (~/.config/gtk-{3,4}.0/gtk.css) are in
    # programs/app-colours.
    #
    # Never gtk-application-prefer-dark-theme for GTK 3: nothing in dconf
    # overrides it there, and it takes the dark half of a light theme too.
    gtk2.extraConfig = "gtk-icon-theme-name = \"${icons}\"";
    gtk3.extraConfig = {
      gtk-theme-name = theme;
      gtk-icon-theme-name = icons;
    };
    gtk4 = {
      colorScheme = "dark";
      extraConfig.gtk-icon-theme-name = icons;
      # don't let HM write gtk-4.0/gtk.css: programs/app-colours has it
      theme = null;
    };
  };

  fonts = {
    fontconfig.defaultFonts = {
      sansSerif = [
        "Rubik"
      ];
      serif = [ "Rubik" ];
      monospace = [ "Hack Nerd Font" ]; # whatever you use now
    };
  };

  home.packages = [
    pkgs.adw-gtk3
    pkgs.papirus-icon-theme
  ];

  home.activation.gtkLooks = lib.hm.dag.entryAfter [ "dconfSettings" ] ''
    gtkLook() {
      local key="/org/gnome/desktop/interface/$1" bus=
      [[ -z "$(${pkgs.dconf}/bin/dconf read "$key" 2>/dev/null || true)" ]] || return 0
      [[ -v DBUS_SESSION_BUS_ADDRESS ]] || bus="${pkgs.dbus}/bin/dbus-run-session --dbus-daemon=${pkgs.dbus}/bin/dbus-daemon"
      run $bus ${pkgs.dconf}/bin/dconf write "$key" "'$2'"
    }
    gtkLook gtk-theme ${theme}
    gtkLook icon-theme ${icons}
    gtkLook color-scheme prefer-dark
    unset -f gtkLook
  '';

  # Polkit authentication agent: shows the password / fingerprint prompt when an
  # app asks for privileges (fprintd-enroll, mounting drives, pkexec, 1Password
  # system unlock...). Without one, polkit silently denies those requests.
  # criticality-shell is the agent now (polkit.enabled in shell.json, its
  # two-key authorisation plate), and only one agent can serve a session.
  # Turn this back on if the shell's polkit.enabled is set to false.
  services.hyprpolkitagent.enable = false;
}
