{ ... }:

{
  programs.git = {
    enable = true;
    lfs.enable = true;

    settings = {
      user = {
        name = "dylan";
        email = "dylanmyers316@gmail.com";
      };
      core.editor = "nvim";
      init.defaultBranch = "main";
      pull.rebase = true;
    };
  };

  # GitHub CLI. The token lives in the system keyring (see
  # 20-modules/nixos/services/keyring.nix), not in ~/.config/gh/hosts.yml.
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
