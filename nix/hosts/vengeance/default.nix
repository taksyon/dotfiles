{
  config,
  pkgs,
  inputs,
  settings,
  ...
}:
{
  imports = [
    ../../nixos/roles/desktop.nix
    ./hardware-configuration.nix
    ./hardware.nix
  ];

  nix.settings = {
    substituters = [ "https://nix-citizen.cachix.org" ];
    trusted-public-keys = [ "nix-citizen.cachix.org-1:lPMkWc2X8XD4/7YPEEwXKKBg+SVbYTVrAaLA2wQTKCo=" ];
  };

  home-manager.users.${settings.user.name} = {
    # Two 32" 4K screens at Hyprland scale 1.6 (programs/hyprland/monitors/vengeance.lua).
    # Firefox's autoscale estimate for them (1.45) came out too small, so match
    # the screens instead.
    local.firefox.devPixelsPerPx = "1.6";

    # foot is dpi-aware, so size 12 comes out physically the same on these
    # ~140 DPI screens as on the laptops, but they sit further away.
    programs.foot.settings.main.font = "Hack Nerd Font Mono:size=14";
  };

  # SDDM's Criticality theme puts the login console on one screen and its aux
  # board on the rest. Left to itself it picks SDDM's primary, which here is
  # DP-2 (the right screen); put the console on DP-3, the main one.
  nixpkgs.overlays = [
    (final: prev: {
      criticality-boot-theme = prev.criticality-boot-theme.override {
        sddmThemeConfig.primaryOutput = "DP-3";
      };
    })
  ];

  boot.kernelPackages = pkgs.linuxPackages_latest;

  # For Star Citizen
  boot.kernel.sysctl = {
    "vm.max_map_count" = 16777216;
    # "fs.file-max" = 524288;
  };

  boot.kernelParams = [
    "zswap.enabled=1"
    "zswap.compressor=zstd"
    "zswap.max_pool_percent=20"
  ];

  # See RAM, ZRAM & Swap
  swapDevices = [
    {
      device = "/var/lib/swapfile";
      size = 64 * 1024; # 64 GB Swap
    }
  ];
  zramSwap.enable = false;
  /*
    zramSwap = {
      enable = true;
      memoryMax = 16 * 1024 * 1024 * 1024; # 16 GB ZRAM
    };
  */

  services.lact.enable = true; # https://mynixos.com/nixpkgs/options/services.lact
  /*
    services.foldingathome = {
      # https://mynixos.com/options/services.foldingathome
      # Protein folding sims -- folding@home
      enable = true;

    };
  */

  users.users.${settings.user.name} = {
    packages = with pkgs; [
      # tricks override to fix audio
      # see https://github.com/fufexan/nix-gaming/issues/165#issuecomment-2002038453
      (inputs.nix-gaming.packages.${pkgs.stdenv.hostPlatform.system}.star-citizen.override {
        tricks = [
          "arial"
          "vcrun2019"
          "win10"
          "sound=alsa"
        ];
      })
    ];
  };

}
