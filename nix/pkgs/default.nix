# Our own packages and package tweaks, as one overlay. Added for every host
# in nixos/system/nix.nix; home-manager shares the system pkgs.
final: prev: {
  brightnessctl = import ./brightnessctl.nix {
    inherit (prev) brightnessctl writeShellScript symlinkJoin;
  };

  sweet-cursors = final.callPackage ./sweet-cursors.nix { };

  qt-qml-docs = final.callPackage ./qt-qml-docs.nix { };
  qml-tools = final.callPackage ./qml-tools.nix { };
}
