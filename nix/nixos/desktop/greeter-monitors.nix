# nix/nixos/desktop/greeter-monitors.nix
{
  config,
  lib,
  pkgs,
  settings,
  host,
  ...
}:

# The login screen's screens, from the same settings.json entries as
# Hyprland's (`monitors.<host>`; programs/hyprland applies them there).
#
# SDDM's greeter runs in KWin, which keeps its own layout in the `sddm`
# user's kwinoutputconfig.json. Left to itself it remembered a layout with
# both of vengeance's screens at 0,0, so they showed the same window: the
# plant board on both, the login console hidden under it. So the layout is
# written here before every greeter start: positions, scale and rotation as
# Hyprland has them, the primary screen first.
#
# KWin matches a saved screen by its EDID (identifier, else hash), not by
# connector name alone, so the file is written at boot with the md5 of each
# connected screen's EDID from /sys/class/drm (KWin's hash); the identifier
# is left empty, which makes KWin match on hash and connector. Screens that
# aren't connected are left out, so KWin finds the setup for the ones that are.
let
  screens = builtins.filter (s: !(s.disabled or false)) (settings.monitors.${host} or [ ]);

  # the console's screen: the one marked primary, else the first
  primary =
    let
      marked = builtins.filter (s: s.primary or false) screens;
    in
    if marked != [ ] then builtins.head marked else builtins.head screens;

  # Hyprland's transform (0-7, wl_output's order) in KWin's words
  kwinTransforms = [
    "Normal"
    "Rotated90"
    "Rotated180"
    "Rotated270"
    "Flipped"
    "Flipped90"
    "Flipped180"
    "Flipped270"
  ];

  scaleOf =
    s: if builtins.isInt (s.scale or null) || builtins.isFloat (s.scale or null) then s.scale else 1;

  # logical width, for screens placed "auto" to the right of the others;
  # null when the mode isn't "WxH..." (e.g. "preferred")
  logicalWidth =
    s:
    let
      m = builtins.match "([0-9]+)x([0-9]+).*" (s.mode or "");
      rotated = lib.mod (s.transform or 0) 2 == 1;
    in
    if m == null then
      null
    else
      builtins.ceil (lib.toInt (builtins.elemAt m (if rotated then 1 else 0)) / scaleOf s);

  # [{ output, x, y, scale, transform, priority }], or null when a position
  # can't be worked out (KWin then makes its own, side by side)
  layout =
    let
      step =
        acc: s:
        if acc == null then
          null
        else
          let
            fixed = builtins.match "(-?[0-9]+)x(-?[0-9]+)" (s.position or "auto");
            x = if fixed != null then lib.toInt (builtins.elemAt fixed 0) else acc.right;
            y = if fixed != null then lib.toInt (builtins.elemAt fixed 1) else 0;
            width = logicalWidth s;
          in
          if x == null || (width == null && acc.rest > 1) then
            null
          else
            {
              right = if width == null then null else lib.max acc.right (x + width);
              rest = acc.rest - 1;
              screens = acc.screens ++ [
                {
                  inherit (s) output;
                  inherit x y;
                  scale = scaleOf s;
                  transform = builtins.elemAt kwinTransforms (s.transform or 0);
                  priority = if s == primary then 0 else builtins.length acc.screens + 1;
                }
              ];
            };
      done = builtins.foldl' step {
        right = 0;
        rest = builtins.length screens;
        screens = [ ];
      } screens;
    in
    if done == null then null else done.screens;

  kwinConfig = "${config.users.users.sddm.home}/.config/kwinoutputconfig.json";

  # the connected screens of `layout`, primary first, as KWin's file
  toKwin = pkgs.writeText "greeter-kwinoutputconfig.jq" ''
    [ .[] | select($hashes[.output]) ] | sort_by(.priority) as $on
    | if $on == [] then empty else
      [ { name: "outputs",
          data: [ $on[] | { connectorName: .output, edidHash: $hashes[.output],
                            edidIdentifier: "", scale, transform } ] },
        { name: "setups",
          data: [ { lidClosed: false,
                    outputs: [ $on | to_entries[] | { enabled: true, outputIndex: .key,
                                                      position: { x: .value.x, y: .value.y },
                                                      priority: .key } ] } ] } ]
      end
  '';

  writeKwinConfig = pkgs.writeShellScript "greeter-kwinoutputconfig" ''
    set -eu
    PATH=${
      lib.makeBinPath [
        pkgs.coreutils
        pkgs.jq
      ]
    }
    layout=${pkgs.writeText "greeter-screens.json" (builtins.toJSON layout)}
    hashes='{}'
    for output in $(jq -r '.[].output' "$layout"); do
      for connector in /sys/class/drm/card*-"$output"; do
        # (sysfs gives every edid file a size of 0, so no -s test)
        [ "$(cat "$connector/status" 2>/dev/null)" = connected ] || continue
        hash=$(md5sum < "$connector/edid" | cut -d' ' -f1)
        # md5 of nothing: no EDID read
        [ "$hash" != d41d8cd98f00b204e9800998ecf8427e ] || continue
        hashes=$(jq -c --arg o "$output" --arg h "$hash" '. + { ($o): $h }' <<< "$hashes")
      done
    done
    install -d -o sddm -g sddm ${dirOf kwinConfig}
    jq --argjson hashes "$hashes" -f ${toKwin} "$layout" > ${kwinConfig}.new
    if [ -s ${kwinConfig}.new ]; then
      chown sddm:sddm ${kwinConfig}.new
      mv ${kwinConfig}.new ${kwinConfig}
    else
      # none of them connected: KWin's own layout, made fresh
      rm -f ${kwinConfig}.new ${kwinConfig}
    fi
  '';

  sddm = config.services.displayManager.sddm;
in
lib.mkIf (sddm.enable && screens != [ ]) {
  systemd.services.display-manager.preStart =
    if sddm.wayland.enable && sddm.wayland.compositor == "kwin" then
      if layout != null then
        "${writeKwinConfig}"
      else
        # positions we can't work out: drop KWin's remembered layout so it
        # makes a fresh one (side by side) rather than reuse a broken one
        "rm -f ${kwinConfig}"
    else
      "";

  # the Criticality theme's operator console on the primary screen, the aux
  # board on the rest (after the overlay that adds the package, nixos/system/nix.nix)
  nixpkgs.overlays = lib.mkAfter (
    lib.optional (builtins.length screens > 1) (
      final: prev: {
        criticality-boot-theme = prev.criticality-boot-theme.override {
          sddmThemeConfig.primaryOutput = primary.output;
        };
      }
    )
  );
}
