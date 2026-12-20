# nix/pkgs/sweet-cursors.nix
# Only the cursor theme out of sweet-nova (which also ships an SDDM theme,
# Kvantum, Plasma look-and-feel, etc. that we don't want installed).
# Installed system-wide (nixos/desktop/hyprland.nix) for SDDM and Hyprland,
# and as home.pointerCursor (home/main-user/theme.nix) for everything else.
{ runCommand, sweet-nova }:

runCommand "sweet-cursors" { } ''
  mkdir -p $out/share/icons
  cp -r ${sweet-nova}/share/icons/Sweet-cursors $out/share/icons/
''
