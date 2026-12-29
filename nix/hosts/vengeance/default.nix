# nix/hosts/vengeance/default.nix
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
    ./sunshine.nix
    ../../nixos/services/claude-sync.nix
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

  # The screens (Hyprland's and the login screen's) are in settings.json,
  # monitors.vengeance: DP-3 primary on the left, DP-2 on the right.

  boot.kernelPackages = pkgs.linuxPackages_latest;

  # Left running most of the time: it may sleep, never hibernate, whatever
  # asks for it. (`systemctl sleep`, the sleep key's, is a plain suspend then;
  # the idle timeouts are idle.hosts.vengeance in shell.json.)
  systemd.sleep.settings.Sleep = {
    AllowHibernation = "no";
    AllowSuspendThenHibernate = "no";
    AllowHybridSleep = "no";
  };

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
