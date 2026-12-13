{ config, ... }:

{
  # Claude Code's memory for the dotfiles project, kept in the repo (encrypted
  # there by git-crypt, see /.gitattributes) so it follows every machine.
  # It lives outside the flake on purpose: livePath would copy the plaintext
  # into the world-readable Nix store with every rebuild.
  home.file.".claude/projects/-home-dylan--dotfiles/memory".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/.dotfiles/claude/memory";
}
