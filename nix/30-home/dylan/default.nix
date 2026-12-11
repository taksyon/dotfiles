{
  config,
  pkgs,
  lib,
  host,
  inputs,
  ...
}:

{
  home.username = "dylan";
  home.homeDirectory = "/home/dylan";

  imports = [
    inputs.caelestia-shell.homeManagerModules.default

    ../../20-modules/home/common/git.nix
    ../../20-modules/home/common/packages.nix
    ../../20-modules/home/common/shell.nix
    ../../20-modules/home/ui/ui.nix
    ../../20-modules/home/ui/night-light.nix
    ../../20-modules/home/apps/vscode.nix
    ../../20-modules/home/apps/neovim.nix
    ../../20-modules/home/apps/caelestia.nix
    ../../20-modules/home/apps/zathura.nix
    ../../20-modules/home/apps/firefox.nix
    ../../20-modules/home/apps/tor-browser.nix
    ../../20-modules/home/apps/i2p-browser.nix

  ];

  programs.home-manager.enable = true;

  home.sessionVariables = {
    EDITOR = "nvim";
    VISUAL = "code";
    PAGER = "more";

  };

  home.stateVersion = "25.11";

  # custom file sourcing
  xdg.configFile."btop/btop.conf".source = ./source/btop/btop.conf;

  home.packages = with pkgs; [
    proton-vpn
  ];

}
