{
  liveSource,
  config,
  pkgs,
  ...
}:
let
  # The owner's link into the checkout (edits apply live, no rebuild);
  # anyone else's copy (liveSource in home/main-user/default.nix).
  live = liveSource;
in
{
  # The shell's own Home Manager module (pkgs/criticality-shell/nix). It wants
  # its flake's `self` only for the default package, which is set below from
  # our overlay instead.
  imports = [
    (import ../../../../pkgs/criticality-shell/nix/hm-module.nix {
      packages = throw "criticality-shell: set programs.criticality-shell.package";
    })
  ];

  # The desktop shell. Hyprland starts it (criticality.lua's setup, called
  # from programs/hyprland/conf/keybinds.lua, which also binds its keys);
  # README in pkgs/criticality-shell.
  programs.criticality-shell = {
    enable = true;
    package = pkgs.criticality-shell;
    systemd.enable = false;
    # ~/.config/hypr/criticality.lua, for that require("criticality")
    hyprland.enable = true;
    # settings left empty: shell.json is linked below so it hot-reloads
  };

  # Every key optional; defaults in pkgs/criticality-shell/README.md
  xdg.configFile."criticality/shell.json".source = live ./shell.json;
}
