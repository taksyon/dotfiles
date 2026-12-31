# nix/home/main-user/default.nix
{
  config,
  pkgs,
  lib,
  inputs,
  settings,
  # this person's entry in `people` (flake.nix): name, description, owner,
  # admin, git
  user,
  ...
}:

# Everyone's home: the owner's and each of settings.json's otherUsers (a
# person's own additions go in home/other-users/<name>.nix). What only makes
# sense for the owner (live links into the checkout, the aliases that edit
# it, Claude's memory) checks `user.owner`.
let
  # Where the owner's checkout of the dotfiles repo is (settings.json's
  # "dotfiles", relative to their home), and this flake in it. Configs that
  # should apply without a rebuild are symlinked into this checkout instead
  # of copied to the store.
  dotfilesDir = "/home/${settings.user.name}/${settings.dotfiles}";
  flakeDir = "${dotfilesDir}/nix";

  # livePath ./some/file: the same file in the checkout above, for
  # config.lib.file.mkOutOfStoreSymlink. It takes a real path, so a moved or
  # misspelled file fails the build instead of leaving a dangling symlink.
  livePath =
    path:
    let
      self = toString inputs.self;
      p = toString path;
    in
    assert lib.assertMsg (builtins.pathExists path) "livePath: ${p} does not exist";
    assert lib.assertMsg (lib.hasPrefix "${self}/" p) "livePath: ${p} is not inside this flake";
    flakeDir + lib.removePrefix self p;

  # liveSource ./some/file: what to link a live config to. For the owner, the
  # file in the checkout (edits apply without a rebuild); for anyone else, a
  # copy in the store, as the checkout is in the owner's home.
  liveSource = path: if user.owner then config.lib.file.mkOutOfStoreSymlink (livePath path) else path;
in
{
  home.username = user.name;
  home.homeDirectory = "/home/${user.name}";

  # for the modules below: the checkout (for what points into it outside
  # the flake), livePath and liveSource
  _module.args = {
    inherit dotfilesDir livePath liveSource;
  };

  imports = [
    ./git.nix
    ./packages.nix
    ./shell.nix
    ./theme.nix
    ./sounds
    ./night-light.nix
    ./keyring.nix
    ./touchscreen
    ./programs/vscode.nix
    ./programs/neovim
    ./programs/hyprland
    ./programs/app-colours
    ./programs/criticality-shell
    ./programs/zathura.nix
    ./programs/firefox
    ./programs/zen-browser.nix
    ./programs/apple-music.nix
    ./programs/tor-browser.nix
    ./programs/i2p-browser.nix
    ./programs/btop
    ./programs/claude.nix
    ./programs/repo-hooks.nix
    ./programs/repo-autopull.nix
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
