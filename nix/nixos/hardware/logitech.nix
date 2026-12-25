# nix/nixos/hardware/logitech.nix
{ ... }:

# Logitech wireless receivers and mice: Solaar (GUI + CLI). Also turns on
# hardware.logitech.wireless, the udev rules that let it talk to them
# without root. Used to set things like a mouse's report (polling) rate.
{
  programs.solaar.enable = false;
}
