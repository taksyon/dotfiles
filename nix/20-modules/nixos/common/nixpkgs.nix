{ pkgs, inputs, ... }:

{
  nixpkgs.config.allowUnfree = true;

  nixpkgs.overlays = [
    # pkgs.vscode-marketplace / pkgs.open-vsx: every VS Code extension
    inputs.nix-vscode-extensions.overlays.default


    # brightnessctl, but when no device is named it skips NVIDIA's backlight.
    # On hybrid laptops (Legion 7a) the NVIDIA driver registers nvidia_0 even
    # though the panel hangs off the AMD iGPU; brightnessctl took it as the
    # default, so brightness keys/gestures/Caelestia's slider did nothing.
    # (NVreg_EnableBacklightHandler=0 used to remove it; driver 615 dropped
    # it.) Only steps in when there's another backlight to use instead, so
    # machines without nvidia_* behave exactly as before.
    (final: prev: {
      brightnessctl =
        let
          real = "${prev.brightnessctl}/bin/brightnessctl";
          script = prev.writeShellScript "brightnessctl" ''
            for arg in "$@"; do
              case "$arg" in
                # device/class chosen, or not a brightness change: as-is
                -d* | --device* | -c* | --class* | -l | --list | -h | --help | -V | --version)
                  exec ${real} "$@" ;;
              esac
            done
            nvidia=false
            pick=""
            for dev in /sys/class/backlight/*; do
              [ -e "$dev" ] || continue
              case "''${dev##*/}" in
                nvidia_*) nvidia=true ;;
                *) [ -n "$pick" ] || pick="''${dev##*/}" ;;
              esac
            done
            if "$nvidia" && [ -n "$pick" ]; then
              exec ${real} --device="$pick" "$@"
            fi
            exec ${real} "$@"
          '';
        in
        prev.symlinkJoin {
          name = "brightnessctl-skip-nvidia-${prev.brightnessctl.version}";
          paths = [ prev.brightnessctl ];
          postBuild = ''
            rm "$out/bin/brightnessctl"
            cp ${script} "$out/bin/brightnessctl"
          '';
          inherit (prev.brightnessctl) meta;
        };
    })
  ];

  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    auto-optimise-store = true;
    # download-buffer-size = "512MiB";
  };

  programs.dconf.enable = true;

  programs.git = {
    enable = true;
    lfs.enable = true;
  };

  programs.java = {
    enable = true;
    package = pkgs.jdk25;
  };

  programs.obs-studio.enable = true;
}
