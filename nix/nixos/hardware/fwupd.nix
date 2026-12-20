# nix/nixos/hardware/fwupd.nix
{ config, pkgs, ... }:

{
  services.fwupd = {
    enable = true;
  };
}
