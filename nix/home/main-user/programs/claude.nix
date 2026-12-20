# nix/home/main-user/programs/claude.nix
{
  config,
  lib,
  dotfilesDir,
  user,
  ...
}:

let
  # Claude Code names a project's folder after its path, every character
  # but letters and digits a dash: /home/dylan/.dotfiles is
  # -home-dylan--dotfiles
  project = lib.stringAsChars (
    c: if builtins.match "[A-Za-z0-9]" c != null then c else "-"
  ) dotfilesDir;
in

{
  # Claude Code's memory for the dotfiles project, kept in the repo (encrypted
  # there by git-crypt, see /.gitattributes) so it follows every machine.
  # It lives outside the flake on purpose: livePath would copy the plaintext
  # into the world-readable Nix store with every rebuild. The owner's alone:
  # the checkout is in their home.
  home.file = lib.mkIf user.owner {
    ".claude/projects/${project}/memory".source =
      config.lib.file.mkOutOfStoreSymlink "${dotfilesDir}/claude/memory";
  };
}
