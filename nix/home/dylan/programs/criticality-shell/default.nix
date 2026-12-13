{
  livePath,
  config,
  pkgs,
  ...
}:
let
  # Out-of-store symlink into the checkout: edits apply live, no rebuild.
  live = path: config.lib.file.mkOutOfStoreSymlink (livePath path);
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

  # Installed (`criticality-shell` on PATH) but not started: Caelestia's
  # shell is still the one Hyprland launches (`caelestia shell -d`). To try
  # it, run `criticality-shell` by hand; README in pkgs/criticality-shell.
  programs.criticality-shell = {
    enable = true;
    package = pkgs.criticality-shell;
    systemd.enable = false;
    # settings left empty: shell.json is linked below so it hot-reloads
  };

  # Every key optional; defaults in pkgs/criticality-shell/README.md
  xdg.configFile."criticality/shell.json".source = live ./shell.json;
}
