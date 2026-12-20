# nix/pkgs/brightnessctl.nix
# brightnessctl, but when no device is named it skips NVIDIA's backlight.
# On hybrid laptops (Legion 7a) the NVIDIA driver registers nvidia_0 even
# though the panel hangs off the AMD iGPU; brightnessctl took it as the
# default, so brightness keys/gestures/Caelestia's slider did nothing.
# (NVreg_EnableBacklightHandler=0 used to remove it; driver 615 dropped
# it.) Only steps in when there's another backlight to use instead, so
# machines without nvidia_* behave exactly as before.
{
  brightnessctl,
  writeShellScript,
  symlinkJoin,
}:

let
  real = "${brightnessctl}/bin/brightnessctl";
  script = writeShellScript "brightnessctl" ''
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
symlinkJoin {
  name = "brightnessctl-skip-nvidia-${brightnessctl.version}";
  paths = [ brightnessctl ];
  postBuild = ''
    rm "$out/bin/brightnessctl"
    cp ${script} "$out/bin/brightnessctl"
  '';
  inherit (brightnessctl) meta;
}
