# nix/pkgs/default.nix
# Our own packages and package tweaks, as one overlay. Added for every host
# in nixos/system/nix.nix; home-manager shares the system pkgs.
final: prev: {
  brightnessctl = import ./brightnessctl.nix {
    inherit (prev) brightnessctl writeShellScript symlinkJoin;
    inherit (final) coreutils util-linux;
  };

  sweet-cursors = final.callPackage ./sweet-cursors.nix { };

  # Coding practice in the terminal, our own (github.com/taksyon/coredrill)
  coredrill = final.callPackage ./coredrill.nix { };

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

  # gnustep-base fails under clang 23 (configure's constant-string check, then
  # a __block ivar). Needed through unar: innoextract unpacks
  # ish-firmware-yoga9, and enableAllFirmware's facetimehd-calibration.
  # Backport of nixpkgs#607236 (merged 2026-12-25); drop once the lock has it,
  # or the patches will fail to apply twice.
  gnustep-base = prev.gnustep-base.overrideAttrs (old: {
    patches = (old.patches or [ ]) ++ [
      (prev.fetchpatch {
        url = "https://github.com/gnustep/libs-base/commit/bace6f54fd5fb882cb3adc79c87cc82d5c6d9c70.patch";
        hash = "sha256-+dYOpMulyB2A4O2yILrE0EhrerEmhmN1jY4xwgdxcYo=";
      })
      (prev.fetchpatch {
        url = "https://github.com/gnustep/libs-base/commit/4a61eee44f537e5f83f68d447c29a6e5b6e40fdc.patch";
        hash = "sha256-f3v4JxHnUnIoyfecXx4B051OKyWXLLpHrUZbP9N4WYI=";
      })
    ];
  });

  # llama.cpp 1.2.0's Vulkan backend builds its own shaderc and downloads the
  # sources, which the sandbox blocks. Hand it nixpkgs' copies instead.
  # Backport of nixpkgs#605331 (merged 2026-12-27); drop once the lock has it.
  llama-cpp-vulkan = prev.llama-cpp-vulkan.overrideAttrs (
    old:
    let
      shadercSources = final.runCommand "llama-cpp-shaderc-sources" { } ''
        cp -r --no-preserve=mode ${final.shaderc.src} $out
        ln -s ${final.glslang.src} $out/third_party/glslang
        ln -s ${final.spirv-tools.src} $out/third_party/spirv-tools
        ln -s ${final.spirv-headers.src} $out/third_party/spirv-headers
      '';
    in
    {
      # shaderc generates sources at build time
      nativeBuildInputs = old.nativeBuildInputs ++ [ final.python3 ];
      cmakeFlags = old.cmakeFlags ++ [
        (final.lib.cmakeFeature "GGML_VULKAN_SHADERC_SOURCE_DIR" shadercSources.outPath)
      ];
    }
  );

  # image-roll (2.1.0, unmaintained since 2022) vendors ashpd 0.3.2, whose
  # untyped call_method calls in dynamic_launcher.rs stopped compiling with
  # rust 1.100 (never-type fallback). Give the two the () they return.
  image-roll = prev.image-roll.overrideAttrs (old: {
    postPatch = (old.postPatch or "") + ''
      f="$cargoDepsCopy/source-registry-0/ashpd-0.3.2/src/desktop/dynamic_launcher.rs"
      sed -i -e 's/call_method($/call_method::<(), _>(/' \
        -e 's/call_method(self.inner(), "Uninstall"/call_method::<(), _>(self.inner(), "Uninstall"/' "$f"
      [ "$(grep -c 'call_method::<(), _>(' "$f")" = 2 ] || { echo "image-roll: ashpd patch no longer applies" >&2; exit 1; }
    '';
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

  # Touchpad scrolling that coasts after a flick in every app window, a
  # Hyprland plugin (home/main-user/programs/hyprland loads it)
  hypr-kinetic-scroll = final.callPackage ./hypr-kinetic-scroll { };

  # hid-parser 0.1.0 (Solaar needs it) asks for flit_core below 4 to build
  # and nixpkgs has 4.2: the build stops at "Unmet dependencies". It builds
  # and passes its tests with 4, so the upper bound comes off. Drop once
  # nixpkgs' hid-parser builds by itself.
  pythonPackagesExtensions = prev.pythonPackagesExtensions ++ [
    (_: pyPrev: {
      hid-parser = pyPrev.hid-parser.overridePythonAttrs (old: {
        postPatch = (old.postPatch or "") + ''
          substituteInPlace pyproject.toml \
            --replace-fail "flit_core >=3.2,<4" "flit_core >=3.2"
        '';
      });
    })
  ];
}
