# nix/hosts/legion7a/sunshine.nix
{ ... }:

{
  imports = [ ../../nixos/apps/sunshine.nix ];

  # Encode on the AMD iGPU, which drives the panel, so the frames stay on
  # one GPU and the RTX 5070 is left to the game (or asleep). The bus id
  # is amdgpuBusId's in hardware.nix, in hex.
  services.sunshine.settings = {
    encoder = "vaapi";
    adapter_name = "/dev/dri/by-path/pci-0000:c3:00.0-render";
  };
}
