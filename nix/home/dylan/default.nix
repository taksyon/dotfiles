{
  config,
  pkgs,
  lib,
  inputs,
  ...
}:

let
  # Where this flake is checked out. Configs that should apply without a
  # rebuild are symlinked into this checkout instead of copied to the store.
  flakeDir = "${config.home.homeDirectory}/.dotfiles/nix";
in
{
  home.username = "dylan";
  home.homeDirectory = "/home/dylan";

  # livePath ./some/file: the same file in the checkout above, for
  # config.lib.file.mkOutOfStoreSymlink. It takes a real path, so a moved or
  # misspelled file fails the build instead of leaving a dangling symlink.
  _module.args.livePath =
    path:
    let
      self = toString inputs.self;
      p = toString path;
    in
    assert lib.assertMsg (builtins.pathExists path) "livePath: ${p} does not exist";
    assert lib.assertMsg (lib.hasPrefix "${self}/" p) "livePath: ${p} is not inside this flake";
    flakeDir + lib.removePrefix self p;

  imports = [
    inputs.caelestia-shell.homeManagerModules.default

    ./git.nix
    ./packages.nix
    ./shell.nix
    ./theme.nix
    ./sounds
    ./night-light.nix
    ./keyring.nix
    ./programs/vscode.nix
    ./programs/neovim
    ./programs/caelestia
    ./programs/criticality-shell
    ./programs/zathura.nix
    ./programs/firefox
    ./programs/tor-browser.nix
    ./programs/i2p-browser.nix
    ./programs/btop
    ./programs/claude.nix
  ];

  programs.home-manager.enable = true;

  home.sessionVariables = {
    EDITOR = "nvim";
    VISUAL = "code";
    PAGER = "more";

  };

  home.stateVersion = "25.11";

  home.packages = with pkgs; [
    proton-vpn
  ];

}
