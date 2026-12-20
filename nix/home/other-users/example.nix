# nix/home/other-users/example.nix
# A person's own additions on top of home/main-user, which every user gets
# (the desktop, Hyprland, the shell, apps, theme). Copy this file to
# <name>.nix, <name> as in settings.json's otherUsers, and it's imported for
# them alone. This one is only a template: nobody is called "example".
#
# Anything home-manager takes works here. What home/main-user sets can be
# changed with lib.mkForce.
{ lib, pkgs, ... }:

{
  # their own apps
  home.packages = with pkgs; [
    # gimp
  ];

  # their git identity (or give "git": { "name", "email" } in settings.json)
  # programs.git.settings.user = { name = "Alex"; email = "alex@example.com"; };

  # their own shell settings: a file next to this one, copied in at rebuild
  # xdg.configFile."criticality/shell.json".source = lib.mkForce ./alex-shell.json;
}
