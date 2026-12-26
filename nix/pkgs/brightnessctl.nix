# nix/pkgs/brightnessctl.nix
# brightnessctl, but when no device is named it skips NVIDIA's backlight.
# On hybrid laptops (Legion 7a) the NVIDIA driver registers nvidia_0 even
# though the panel hangs off the AMD iGPU; brightnessctl took it as the
# default, so brightness keys/gestures/Caelestia's slider did nothing.
# (NVreg_EnableBacklightHandler=0 used to remove it; driver 615 dropped
# it.) Only steps in when there's another backlight to use instead, so
# machines without nvidia_* behave exactly as before.
#
# It also checks that an amdgpu panel followed. On the Legion's OLED (kernel
# 7.4) the panel now and then stops taking new levels: the driver sends them
# over the display's AUX channel and calls it done whatever came of it, so
# `brightness` moves and `actual_brightness` stays (caught 2026-12-26: 25 %
# asked, 1 % shown). Reading the level back and writing it again ended that.
# Each time it was needed is in the journal: journalctl -t brightnessctl
{
  brightnessctl,
  coreutils,
  util-linux,
  writeShellScript,
  symlinkJoin,
}:

let
  real = "${brightnessctl}/bin/brightnessctl";
  script = writeShellScript "brightnessctl" ''
    backlights=''${BRIGHTNESSCTL_BACKLIGHTS:-/sys/class/backlight}
    real=''${BRIGHTNESSCTL_REAL:-${real}}
    named=false # device/class chosen, or not a brightness change: as-is
    sets=false
    for arg in "$@"; do
      case "$arg" in
        -d* | --device* | -c* | --class* | -l | --list | -h | --help | -V | --version)
          named=true ;;
        s | set) sets=true ;;
      esac
    done
    if ! "$named"; then
      nvidia=false
      pick=""
      for dev in "$backlights"/*; do
        [ -e "$dev" ] || continue
        case "''${dev##*/}" in
          nvidia_*) nvidia=true ;;
          *) [ -n "$pick" ] || pick="''${dev##*/}" ;;
        esac
      done
      if "$nvidia" && [ -n "$pick" ]; then
        set -- --device="$pick" "$@"
      fi
    fi
    "$sets" || exec "$real" "$@"
    "$real" "$@"
    status=$?

    # did the panel follow? (0: it is off. A panel may stop short of the
    # top: anything over half way counts when more was asked)
    follows() {
      read -r asked <"$1/brightness" && read -r shown <"$1/actual_brightness" && read -r max <"$1/max_brightness" || return 0
      [ "$shown" -gt 0 ] || return 0
      off=$((asked - shown))
      [ "''${off#-}" -gt $((max / 50)) ] || return 0
      [ "$off" -gt 0 ] && [ "$shown" -gt $((max / 2)) ]
    }
    for dev in "$backlights"/amdgpu_*; do
      [ -e "$dev" ] || continue
      stuck=""
      for again in 1 2 3; do
        ${coreutils}/bin/sleep 0.05
        ! follows "$dev" || break
        [ -n "$stuck" ] || stuck="''${dev##*/} stayed at $shown of $max with $asked asked"
        # (what is asked by now, which may be a later change than this one)
        "$real" -q --device="''${dev##*/}" set "$asked"
      done
      if [ -n "$stuck" ]; then
        ${coreutils}/bin/sleep 0.05
        follows "$dev" && end="follows again" || end="still stuck"
        ${util-linux}/bin/logger -t brightnessctl "$stuck; written again: $end at $shown"
      fi
    done
    exit $status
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
