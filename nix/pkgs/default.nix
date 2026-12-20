# nix/pkgs/default.nix
# Our own packages and package tweaks, as one overlay. Added for every host
# in nixos/system/nix.nix; home-manager shares the system pkgs.
final: prev: {
  brightnessctl = import ./brightnessctl.nix {
    inherit (prev) brightnessctl writeShellScript symlinkJoin;
  };

  sweet-cursors = final.callPackage ./sweet-cursors.nix { };

  # Cider 2 (Apple Music client): paid and closed-source, so the AppImage is
  # bought, downloaded by hand to ~/.local/share/appimages/ and added to the
  # store with `nix-store --add-fixed sha256 <file>` (requireFile). Other
  # hosts: rsync that folder over, --add-fixed there, rebuild locally.
  cider-2 = final.callPackage ./cider-2.nix { };

  # Sensor hub firmware for yoga9i's accelerometers, out of Lenovo's Windows
  # driver (hosts/yoga9i/hardware.nix)
  ish-firmware-yoga9 = final.callPackage ./ish-firmware-yoga9.nix { };

  qt-qml-docs = final.callPackage ./qt-qml-docs.nix { };
  qml-tools = final.callPackage ./qml-tools.nix { };

  # Hyprland, patched: during a focus grab (the shell's launcher, panels) a
  # pointer over an XWayland window reached the shell in that window's X11
  # pixels (x scale), so the shell saw it far from where it was. Drop once
  # upstream has it.
  # And: screencopy sessions were never freed. One was kept for every client
  # that had captured the screen, long after it exited, and at a fractional
  # scale every frame of a region capture made a new one; the renderer walks
  # them all for each texture, so the main thread ended up near a full core.
  # Now a client's sessions stop when it disconnects, and a region's session
  # is found again by the box that was asked for.
  hyprland = prev.hyprland.overrideAttrs (old: {
    patches = (old.patches or [ ]) ++ [
      ./hyprland-grab-x11-coords.patch
      ./hyprland-screenshare-sessions.patch
    ];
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
