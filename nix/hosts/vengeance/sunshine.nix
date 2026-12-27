# nix/hosts/vengeance/sunshine.nix
{ pkgs, ... }:

{
  imports = [ ../../nixos/apps/sunshine.nix ];

  services.sunshine = {
    # Built with CUDA. The stock build doesn't find libcuda, so NVENC fails
    # and it falls back to another encoder; with CUDA a frame also goes from
    # the screen to the encoder without a copy through RAM, which is a lot
    # at 4K. No binary cache has this one: it compiles, about two minutes.
    package = pkgs.sunshine.override {
      cudaSupport = true;
      cudaPackages = pkgs.cudaPackages;
    };
    settings = {
      encoder = "nvenc";
      # The primary screen (settings.json, monitors.vengeance); otherwise it
      # takes whichever the compositor lists first.
      output_name = "DP-3";
    };
  };
}
