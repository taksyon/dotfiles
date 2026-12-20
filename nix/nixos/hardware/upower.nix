# nix/nixos/hardware/upower.nix
{ config, pkgs, ... }:

{
  services.upower = {
    enable = true;
  };
}
