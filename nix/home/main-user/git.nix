# nix/home/main-user/git.nix
{ lib, user, ... }:

{
  programs.git = {
    enable = true;
    lfs.enable = true;

    settings = {
      # settings.json: the owner's "git", another user's own if given
      user = lib.mkIf (user.git != null) { inherit (user.git) name email; };
      core.editor = "nvim";
      init.defaultBranch = "main";
      pull.rebase = true;

      # Send GitHub SSH remotes (git@github.com:..., ssh://git@github.com/...)
      # over HTTPS, so every repo authenticates with the gh token from the
      # keyring instead of asking for the SSH key's passphrase after each boot.
      url."https://github.com/".insteadOf = [
        "git@github.com:"
        "ssh://git@github.com/"
      ];
    };
  };

  # GitHub CLI. The token lives in the system keyring (see
  # nixos/desktop/keyring.nix), not in ~/.config/gh/hosts.yml.
  programs.gh = {
    enable = true;
    # Adds `gh auth git-credential` as git's credential helper for
    # github.com / gist.github.com. ~/.config/git/config is read-only (managed
    # here), so `gh auth setup-git` can't write it itself.
    gitCredentialHelper.enable = true;
    settings = {
      git_protocol = "https";
      aliases.co = "pr checkout";
    };
  };
}
