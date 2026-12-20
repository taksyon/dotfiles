# nix/home/main-user/programs/repo-hooks.nix
{
  lib,
  pkgs,
  dotfilesDir,
  user,
  ...
}:

{
  # The dotfiles checkout runs the repo's own git hooks (/.githooks: they
  # keep /settings-files, the links to every settings file and its notes,
  # in step with the tree). core.hooksPath is a setting of the clone, so a
  # new machine gets it here, and its links with it. The owner's alone: the
  # checkout is in their home.
  home.activation.dotfilesGitHooks = lib.mkIf user.owner (
    lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      if [ -d "${dotfilesDir}/.git" ] && [ -x "${dotfilesDir}/.githooks/link-settings-files" ]; then
        run ${lib.getExe pkgs.git} -C "${dotfilesDir}" config core.hooksPath .githooks
        (cd "${dotfilesDir}" && PATH="${lib.makeBinPath [ pkgs.git pkgs.coreutils pkgs.gnugrep ]}:$PATH" run ./.githooks/link-settings-files) || true
      fi
    ''
  );
}
