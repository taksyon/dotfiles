{
  config,
  lib,
  pkgs,
  ...
}:

# Bigscreen Beyond 2, as a screen: the desktop shown in the headset, no games.
# Untested: written before the headset was here. See README.md beside this
# for what to check first and what is still open.
#
# The headset is a DisplayPort 1.4 sink that only works compressed (DSC), on
# a discrete GPU. It tells the kernel it is not a monitor, so Hyprland leaves
# it alone and Monado (../../apps/vr.nix) leases it; WayVR then draws the
# desktop's screens in it.
let
  # what both hosts run (hosts/*/hardware.nix); named here and not read back
  # from hardware.nvidia.package, which this file sets
  nvidia = config.boot.kernelPackages.nvidiaPackages.latest;
in
{
  imports = [ ../../apps/vr.nix ];

  # The headset's HID interface (brightness, fan, LED: what Monado's SteamVR
  # Lighthouse driver and the Beyond utility talk to), its firmware mode, and
  # the 2e's eye cameras in DFU mode. Ids from the Linux VR Adventures wiki.
  services.udev.extraRules = ''
    KERNEL=="hidraw*", SUBSYSTEM=="hidraw", ATTRS{idVendor}=="35bd", ATTRS{idProduct}=="0101", GROUP="users", MODE="0660"
    KERNEL=="hidraw*", SUBSYSTEM=="hidraw", ATTRS{idVendor}=="35bd", ATTRS{idProduct}=="4004", GROUP="users", MODE="0660"
    SUBSYSTEM=="usb", ATTRS{idVendor}=="35bd", ATTRS{idProduct}=="0282", GROUP="users", MODE="0660"
  '';

  # NVIDIA's open module compresses 8 bpp DSC with tables that aren't the
  # standard's, which the Beyond shows as rainbow static. The fix is
  # triple-groove's (github.com/triple-groove/nvidia-bsb-dsc-fix), the
  # version for drivers 610 and later; it patches the open module only.
  assertions = [
    {
      assertion = config.hardware.nvidia.open && lib.versionAtLeast nvidia.version "610";
      message = "bigscreen-beyond: the DSC fix here is for NVIDIA's open kernel module, driver 610 or later";
    }
  ];
  hardware.nvidia.package = lib.mkForce (
    nvidia
    // {
      open = nvidia.open.overrideAttrs (old: {
        patches = (old.patches or [ ]) ++ [ ./nvidia-bsb-dsc-fix.patch ];
      });
    }
  );

  environment.systemPackages = [
    pkgs.wayvr # the desktop's screens, in the headset
  ];
}
