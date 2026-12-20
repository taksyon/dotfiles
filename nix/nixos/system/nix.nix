# nix/nixos/system/nix.nix
{ inputs, ... }:

{
  nixpkgs.config.allowUnfree = true;

  nixpkgs.overlays = [
    # pkgs.vscode-marketplace / pkgs.open-vsx: every VS Code extension
    inputs.nix-vscode-extensions.overlays.default

    # Our own packages and tweaks (pkgs/): brightnessctl that skips NVIDIA's
    # dummy backlight, and sweet-cursors
    (import ../../pkgs)
  ];

  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    auto-optimise-store = true;
    # download-buffer-size = "512MiB";
  };

  # Garbage collection
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };
}
