# nix/home/main-user/programs/firefox/default.nix
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.local.firefox;

  userChrome = ./userChrome.css;

  # Firefox 147+ creates new profiles under ~/.config/mozilla/firefox; older
  # installs (and profiles migrated from them) live in ~/.mozilla/firefox.
  # Every profile directory, in both places, that Firefox has actually used.
  forEachProfile = body: ''
    for profile in "$HOME"/.mozilla/firefox/*/ "''${XDG_CONFIG_HOME:-$HOME/.config}"/mozilla/firefox/*/; do
      [ -f "$profile/prefs.js" ] || continue
      ${body}
    done
  '';

  # Sets layout.css.devPixelsPerPx (how many screen pixels one CSS pixel is,
  # i.e. Firefox's UI + page zoom) from the screen's real pixel density, read
  # from the kernel (no compositor needed, so it also works at boot):
  #   dpi   = native width in px / physical width in inches   (EDID)
  #   scale = dpi / reference dpi, rounded to 0.05, kept within 1..3
  # The reference is how dense a screen can be before things look too small.
  # 96 is the CSS/desktop standard; laptop panels sit closer to your eyes, so
  # they get their own (higher) reference. Lower a reference = bigger Firefox.
  # On Wayland this replaces the compositor's scale for Firefox, it doesn't
  # multiply with it.
  autoscale = pkgs.writeShellApplication {
    name = "firefox-autoscale";
    runtimeInputs = with pkgs; [
      coreutils
      gawk
      gnugrep
    ];
    text = ''
      # Usage: firefox-autoscale           show what would be set and why
      #        firefox-autoscale --apply   also write it to every profile's user.js
      apply=false
      [ "''${1:-}" = "--apply" ] && apply=true

      override=${lib.escapeShellArg (if cfg.devPixelsPerPx == null then "" else toString cfg.devPixelsPerPx)}
      ref_internal=${toString cfg.referenceDpi.internal}
      ref_external=${toString cfg.referenceDpi.external}
      marker="// managed by firefox-autoscale (nix: 20-modules/home/apps/firefox.nix)"

      # The built-in panel if there is one, else the first connected screen
      pick_connector() {
        local c first=""
        for c in /sys/class/drm/card*-*; do
          [ -r "$c/status" ] || continue
          [ "$(<"$c/status")" = connected ] || continue
          case "''${c##*/}" in
            *-eDP-* | *-LVDS-* | *-DSI-*) echo "$c"; return 0 ;;
          esac
          [ -n "$first" ] || first="$c"
        done
        [ -n "$first" ] || return 1
        echo "$first"
      }

      if [ -n "$override" ]; then
        scale="$override"
        echo "firefox-autoscale: devPixelsPerPx = $scale (fixed in nix config)"
      else
        conn="$(pick_connector || true)"
        if [ -z "$conn" ]; then
          echo "firefox-autoscale: no connected screen found, leaving Firefox alone" >&2
          exit 0
        fi
        name="''${conn##*/}"; name="''${name#card*-}"

        # Native resolution: the kernel lists the preferred mode first
        mode="$(head -n1 "$conn/modes")"
        width_px="''${mode%%x*}"

        # Physical width in mm: first detailed timing descriptor (bytes 66 and
        # the high nibble of 68), else the coarse cm value in byte 21
        mapfile -t edid < <(od -An -v -tu1 "$conn/edid" | tr -s ' ' '\n' | grep .)
        if [ "''${#edid[@]}" -lt 128 ]; then
          echo "firefox-autoscale: $name has no usable EDID, leaving Firefox alone" >&2
          exit 0
        fi
        width_mm=$(( edid[66] + ((edid[68] >> 4) << 8) ))
        [ "$width_mm" -gt 0 ] || width_mm=$(( edid[21] * 10 ))
        if [ "$width_mm" -le 0 ]; then
          echo "firefox-autoscale: $name doesn't report its size (projector/TV?), leaving Firefox alone" >&2
          exit 0
        fi

        case "$name" in
          eDP-* | LVDS-* | DSI-*) ref="$ref_internal"; kind="built-in" ;;
          *) ref="$ref_external"; kind="external" ;;
        esac

        read -r dpi scale < <(awk -v px="$width_px" -v mm="$width_mm" -v ref="$ref" 'BEGIN {
          dpi = px * 25.4 / mm
          s = int(dpi / ref * 20 + 0.5) / 20
          if (s < 1) s = 1
          if (s > 3) s = 3
          printf "%.0f %.2f\n", dpi, s
        }')
        echo "firefox-autoscale: $name ($kind) ''${mode}, ''${width_mm}mm wide = ''${dpi} dpi; / ''${ref} -> devPixelsPerPx = $scale"
      fi

      if [ "$apply" != true ]; then exit 0; fi

      line="user_pref(\"layout.css.devPixelsPerPx\", \"$scale\"); $marker"
      ${forEachProfile ''
        userjs="$profile/user.js"
        : > "$userjs.tmp"
        if [ -f "$userjs" ]; then
          grep -vF "$marker" "$userjs" >> "$userjs.tmp" || true
        fi
        echo "$line" >> "$userjs.tmp"
        mv "$userjs.tmp" "$userjs"
        echo "firefox-autoscale: wrote $userjs (applies next time Firefox starts)"
      ''}
    '';
  };
in
{
  options.local.firefox = {
    autoScale = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Set Firefox's layout.css.devPixelsPerPx from the screen's pixel density on every activation.";
    };
    devPixelsPerPx = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      example = "1.75";
      description = "Fixed value instead of the estimate (e.g. per host).";
    };
    referenceDpi = {
      internal = lib.mkOption {
        type = lib.types.int;
        # ~120 is what Windows/macOS defaults work out to on laptops; a bit
        # lower because Firefox's UI came out too small at the system scale
        default = 110;
        description = "DPI that maps to scale 1.0 on built-in (laptop) panels. Lower = bigger.";
      };
      external = lib.mkOption {
        type = lib.types.int;
        default = 96;
        description = "DPI that maps to scale 1.0 on external monitors. Lower = bigger.";
      };
    };
  };

  config = {
    # `firefox-autoscale` on its own shows the estimate without changing anything
    home.packages = lib.mkIf cfg.autoScale [ autoscale ];

    # Firefox itself is installed/configured system-wide (programs.firefox in
    # nixos/desktop/firefox.nix). Profiles aren't managed by Nix and their
    # directory names are random per machine, so link userChrome.css into every
    # existing profile on activation instead of hard-coding a profile path.
    home.activation.firefoxUserChrome = lib.hm.dag.entryAfter [ "writeBoundary" ] (forEachProfile ''
      run mkdir -p "$profile/chrome"
      run ln -sfn ${userChrome} "$profile/chrome/userChrome.css"
    '');

    home.activation.firefoxAutoScale = lib.mkIf cfg.autoScale (
      lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        run ${lib.getExe autoscale} --apply
      ''
    );
  };
}
