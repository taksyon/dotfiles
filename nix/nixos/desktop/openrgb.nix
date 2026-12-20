# nix/nixos/desktop/openrgb.nix
{ pkgs, ... }:

# RGB lighting control. Off on legion7a (hosts/legion7a/hardware.nix).
{
  services.hardware.openrgb = {
    enable = true;
    # optional if you want plugins:
    package = pkgs.openrgb-with-all-plugins;
  };
}
