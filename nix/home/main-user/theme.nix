# nix/home/main-user/theme.nix
{ config, pkgs, ... }:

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

    colorScheme = "dark";
    font = {
      name = "Rubik";
      size = 16;
    };
    # The colours laid over the theme (~/.config/gtk-{3,4}.0/gtk.css) are in
    # programs/app-colours.
    theme = {
      name = "adw-gtk3-dark";
      package = pkgs.adw-gtk3;
    };
    iconTheme = {
      name = "Papirus-Dark";
      package = pkgs.papirus-icon-theme;
    };
    # don't let HM write gtk-4.0/gtk.css: programs/app-colours has it
    gtk4.theme = null;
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

  dconf.settings."org/gnome/desktop/interface" = {
    gtk-theme = "adw-gtk3-dark";
    icon-theme = "Papirus-Dark";
    color-scheme = "prefer-dark";
  };

  # Polkit authentication agent: shows the password / fingerprint prompt when an
  # app asks for privileges (fprintd-enroll, mounting drives, pkexec, 1Password
  # system unlock...). Without one, polkit silently denies those requests.
  # criticality-shell is the agent now (polkit.enabled in shell.json, its
  # two-key authorisation plate), and only one agent can serve a session.
  # Turn this back on if the shell's polkit.enabled is set to false.
  services.hyprpolkitagent.enable = false;
}
