{ config, pkgs, ... }:
{
  # Neovim + LazyVim.
  #
  # The Lua config lives in 30-home/dylan/source/nvim and is linked out of the
  # store, so it stays writable: lazy.nvim can update lazy-lock.json and
  # lazyvim.json, and edits take effect without a rebuild. Plugins are fetched
  # by lazy.nvim into ~/.local/share/nvim on first launch.
  programs.neovim = {
    enable = true;
    viAlias = true;
    vimAlias = true;
    withNodeJs = true;
    withPython3 = true;
    withRuby = false;

    # Keep home-manager from writing ~/.config/nvim/init.lua (LazyVim owns it).
    sideloadInitLua = true;

    # Tools LazyVim / Mason / treesitter expect on PATH (only inside nvim).
    extraPackages = with pkgs; [
      git
      gcc
      gnumake
      tree-sitter
      ripgrep
      fd
      fzf
      lazygit
      curl
      wget
      unzip
      gzip
      nodejs
      python3

      # Nix LSP/formatter: Mason binaries can't build these on NixOS
      nil
      nixfmt
    ];
  };

  xdg.configFile."nvim".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/.dotfiles/nix/30-home/dylan/source/nvim";
}
