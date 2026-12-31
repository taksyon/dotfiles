# nix/home/main-user/programs/repo-autopull.nix
{
  config,
  lib,
  pkgs,
  user,
  ...
}:

# Repos that follow their remote by themselves: every few minutes each one
# is fetched and its branch fast-forwarded, so a push from one machine
# reaches the others with nobody pulling there. Only ever a fast-forward:
# a repo with commits of its own not yet pushed, with uncommitted changes
# to a file the remote changed too, or in the middle of a rebase or merge
# is left exactly as it is, and says why in the journal
# (`journalctl --user -u repo-autopull`). A machine with no clone at the
# path is skipped.
#
# GitHub's token comes from the keyring through gh's credential helper
# (git.nix), which a user service reaches once the session is unlocked.
let
  # Under the home directory.
  repos = [ "Education" ];

  autopull = pkgs.writeShellApplication {
    name = "repo-autopull";
    runtimeInputs = [
      pkgs.git
      pkgs.git-lfs
      pkgs.coreutils
    ];
    text = ''
      export GIT_TERMINAL_PROMPT=0
      for repo in "$@"; do
        name=$(basename "$repo")
        if [ ! -d "$repo/.git" ]; then
          echo "$name: no clone at $repo, skipped"
          continue
        fi
        cd "$repo"
        if [ -e .git/index.lock ] || [ -d .git/rebase-merge ] || [ -d .git/rebase-apply ] \
          || [ -e .git/MERGE_HEAD ] || [ -e .git/CHERRY_PICK_HEAD ] || [ -e .git/BISECT_LOG ]; then
          echo "$name: git is in the middle of something, left alone"
          continue
        fi
        if ! upstream=$(git rev-parse --abbrev-ref --symbolic-full-name '@{upstream}' 2>/dev/null); then
          echo "$name: this branch follows no remote branch, left alone"
          continue
        fi
        if ! timeout 120 git fetch --quiet "''${upstream%%/*}"; then
          echo "$name: fetch failed (offline, or the keyring is locked), left alone"
          continue
        fi
        if [ "$(git rev-list --count "HEAD..$upstream")" = 0 ]; then
          continue
        fi
        if [ "$(git rev-list --count "$upstream..HEAD")" != 0 ]; then
          echo "$name: has commits not on $upstream and is behind it, left alone: pull by hand"
          continue
        fi
        before=$(git rev-parse --short HEAD)
        if git merge --ff-only --quiet "$upstream"; then
          echo "$name: $before -> $(git rev-parse --short HEAD)"
        else
          echo "$name: uncommitted changes are in the way of $upstream, left alone: pull by hand"
        fi
      done
    '';
  };
in
lib.mkIf user.owner {
  systemd.user.services.repo-autopull = {
    Unit.Description = "Fast-forward the repos that follow their remote";
    Service = {
      Type = "oneshot";
      ExecStart = "${lib.getExe autopull} ${
        lib.escapeShellArgs (map (r: "${config.home.homeDirectory}/${r}") repos)
      }";
      Nice = 10;
    };
  };

  systemd.user.timers.repo-autopull = {
    Unit.Description = "Fast-forward the repos that follow their remote, every 5 minutes";
    Timer = {
      OnStartupSec = "2min";
      OnUnitActiveSec = "5min";
    };
    Install.WantedBy = [ "timers.target" ];
  };
}
