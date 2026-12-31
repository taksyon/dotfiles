# nix/nixos/hardware/logitech.nix
{ pkgs, ... }:

# Logitech wireless receivers and mice: Solaar (GUI + CLI). Also turns on
# hardware.logitech.wireless, the udev rules that let it talk to them
# without root. Used to set things like a mouse's report (polling) rate.
#
# Solaar can't rebind the buttons of a gaming mouse that keeps them in
# onboard profiles (the G502 Lightspeed): Piper can, through ratbagd, and
# writes them into the mouse itself.
{
  programs.solaar.enable = true;

  services.ratbagd.enable = true;
  environment.systemPackages = [ pkgs.piper ];
}
