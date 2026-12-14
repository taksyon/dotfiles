{
  config,
  pkgs,
  lib,
  inputs,
  settings,
  ...
}:

let
  # Where the dotfiles repo is checked out (settings.json's "dotfiles",
  # relative to home), and this flake in it. Configs that should apply
  # without a rebuild are symlinked into this checkout instead of copied to
  # the store.
  dotfilesDir = "${config.home.homeDirectory}/${settings.dotfiles}";
  flakeDir = "${dotfilesDir}/nix";
in
{
  home.username = settings.user.name;
  home.homeDirectory = "/home/${settings.user.name}";

  # the checkout, for modules that point into it outside the flake
  _module.args.dotfilesDir = dotfilesDir;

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
