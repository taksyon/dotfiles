# nix/nixos/roles/desktop.nix
{ ... }:

{
  imports = [
    ./graphical.nix
    ../apps/vr.nix
    ../apps/virtualisation.nix
  ];

  hardware.bluetooth.settings = {
    General = {
      Enable = "Source,Sink,Media,Socket";
      Experimental = true;
    };
  };

  services.tlp.enable = false;
  services.power-profiles-daemon.enable = true;
}
