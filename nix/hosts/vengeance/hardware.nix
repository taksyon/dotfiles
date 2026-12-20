# nix/hosts/vengeance/hardware.nix
{
  host,
  inputs,
  config,
  pkgs,
  lib,
  ...
}:

{

  hardware.cpu.intel.updateMicrocode = true;
  hardware.enableRedistributableFirmware = true;

  # hardware.ckb-next.enable = true;

  # Load nvidia driver for Xorg and Wayland
  services.xserver.videoDrivers = [ "nvidia" ];

  hardware.nvidia = {

    # Modesetting is required.
    modesetting.enable = true;

    # Nvidia power management. Experimental, and can cause sleep/suspend to fail.
    # Enable this if you have graphical corruption issues or application crashes after waking
    # up from sleep. This fixes it by saving the entire VRAM memory to /tmp/ instead
    # of just the bare essentials.
    powerManagement.enable = true;

    # Fine-grained power management. Turns off GPU when not in use.
    # Experimental and only works on modern Nvidia GPUs (Turing or newer).
    powerManagement.finegrained = false;

    # Use the NVidia open source kernel module (not to be confused with the
    # independent third-party "nouveau" open source driver).
    # Support is limited to the Turing and later architectures. Full list of
    # supported GPUs is at:
    # https://github.com/NVIDIA/open-gpu-kernel-modules#compatible-gpus
    # Only available from driver 515.43.04+
    open = true;

    # Enable the Nvidia settings menu,
    # accessible via `nvidia-settings`.
    nvidiaSettings = true;

    # Optionally, you may need to select the appropriate driver version for your specific GPU.
    package = config.boot.kernelPackages.nvidiaPackages.latest;
  };

  nixpkgs.overlays = [
    (final: prev: {
      ckb-next = prev.ckb-next.overrideAttrs (old: {
        cmakeFlags = (old.cmakeFlags or [ ]) ++ [
          "-DUSE_DBUS_MENU=0"
        ];
      });
    })
  ];

  hardware.ckb-next.enable = true;

  environment.systemPackages = with pkgs; [
    hyprmon # for configuring monitors with keyboard and mouse
    # Use XWayland: the native wine wayland driver misaligns the mouse cursor in-game
    (inputs.nix-citizen.packages.${stdenv.hostPlatform.system}.rsi-launcher.override {
      enforceWaylandDrv = false;
    })
  ];
}
