# nix/home/main-user/programs/btop/default.nix
{ ... }:

{
  xdg.configFile."btop/btop.conf".source = ./btop.conf;
  # themes/caelestia.theme isn't linked (btop.conf uses the TTY theme).
}
