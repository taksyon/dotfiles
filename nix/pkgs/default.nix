# Our own packages and package tweaks, as one overlay. Added for every host
# in nixos/system/nix.nix; home-manager shares the system pkgs.
final: prev: {
  brightnessctl = import ./brightnessctl.nix {
    inherit (prev) brightnessctl writeShellScript symlinkJoin;
  };

  sweet-cursors = final.callPackage ./sweet-cursors.nix { };

  qt-qml-docs = final.callPackage ./qt-qml-docs.nix { };
  qml-tools = final.callPackage ./qml-tools.nix { };

  # Hyprland, patched: during a focus grab (the shell's launcher, panels) a
  # pointer over an XWayland window reached the shell in that window's X11
  # pixels (x scale), so the shell saw it far from where it was. Drop once
  # upstream has it.
  hyprland = prev.hyprland.overrideAttrs (old: {
    patches = (old.patches or [ ]) ++ [ ./hyprland-grab-x11-coords.patch ];
  });

  # Proton VPN: opening it while the tray copy runs shows the window, the
  # hand-over no longer segfaults, and the tray icon survives shell restarts
  proton-vpn = import ./proton-vpn.nix { inherit (prev) proton-vpn; };

  # Boot theme for GRUB, Plymouth and SDDM; its own repo, checked out here as
  # a git submodule. One package with an output each: .plymouth
  # (nixos/roles/graphical.nix), .grub (.override { grubResolution = ...; },
  # nixos/system/boot.nix), .sddm (the theme and its input module,
  # nixos/desktop/hyprland.nix)
  criticality-boot-theme = final.callPackage ./criticality-boot-theme/nix/local.nix { };

  # Status bar and lock screen after Caelestia's, in the Criticality palette
  # (Quickshell + a C++ QML plugin); its own repo, checked out here as a git
  # submodule. Installed by home/main-user/programs/criticality-shell
  criticality-shell = final.callPackage ./criticality-shell/nix/local.nix { };
}
