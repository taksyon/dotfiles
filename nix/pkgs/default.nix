# Our own packages and package tweaks, as one overlay. Added for every host
# in nixos/system/nix.nix; home-manager shares the system pkgs.
final: prev: {
  brightnessctl = import ./brightnessctl.nix {
    inherit (prev) brightnessctl writeShellScript symlinkJoin;
  };

  sweet-cursors = final.callPackage ./sweet-cursors.nix { };

  qt-qml-docs = final.callPackage ./qt-qml-docs.nix { };
  qml-tools = final.callPackage ./qml-tools.nix { };

  # Boot splash; its own repo, checked out here as a git submodule
  criticality-plymouth-theme = final.callPackage ./criticality-plymouth-theme/plymouth-criticality { };
  # its GRUB half; .override { resolution = ...; } (see nixos/system/boot.nix)
  criticality-grub-theme = final.callPackage ./criticality-plymouth-theme/plymouth-criticality/grub { };
  # and its SDDM half (nixos/desktop/hyprland.nix)
  criticality-sddm-theme = final.callPackage ./criticality-plymouth-theme/plymouth-criticality/sddm { };
}
