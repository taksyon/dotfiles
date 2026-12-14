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
  criticality-plymouth-theme = final.callPackage ./criticality-boot-theme/criticality-boot { };
  # its GRUB half; .override { resolution = ...; } (see nixos/system/boot.nix)
  criticality-grub-theme = final.callPackage ./criticality-boot-theme/criticality-boot/grub { };
  # and its SDDM half (nixos/desktop/hyprland.nix)
  criticality-sddm-theme = final.callPackage ./criticality-boot-theme/criticality-boot/sddm { };
  # with its input module (QML plugin for the greeter: touchpad swipes,
  # Caps/Num Lock state under Wayland)
  criticality-sddm-input = final.callPackage ./criticality-boot-theme/criticality-boot/sddm/input { };

  # Status bar and lock screen after Caelestia's, in the Criticality palette
  # (Quickshell + a C++ QML plugin); its own repo, checked out here as a git
  # submodule. Installed by home/dylan/programs/criticality-shell
  criticality-shell = final.callPackage ./criticality-shell/nix/package.nix { };
}
