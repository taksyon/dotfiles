<!-- CLAUDE.md -->
# Dotfiles

NixOS + Home Manager flake in `nix/` (see `nix/README.md`), one config per
host in `nix/hosts/` (legion7a, vengeance, yoga9i).

## Commits

Commit directly on `main` and push to origin; don't create a branch first.
Single-user repo with linear history: nothing reviews branches, and NixOS
builds from the working tree with its own rollback, so a branch only adds a
merge step.

- Commit and push a change once it is finished and checked (it evaluates
  or builds, or its checks pass), without asking and without ending a reply
  with an offer to commit. Say in the reply what went in. The user asked for
  this on 2026-12-18 and again, for this repo by name, on 2026-12-24.
- The repo is public and a push publishes at once, so nobody looks first
  but you: read the diff for secrets and personal details before every
  commit, add files by name (never `git add -A` or `commit -a`), and leave
  the user's own uncommitted edits alone unless they ask for them.
  `shell.json` is the one exception: the user's settings edits go in
  unasked, always as their own `shell.json: settings` commit.
- Still ask first before anything hard to undo: a force push, rewriting
  history, deleting files that are not yours, and merging a branch into
  criticality-shell's `main`.
- criticality-shell changes go in with the pointer bump here, and whatever
  dotfiles changes go with them, once they build and check out.
- Outside criticality-shell: if a change deserves a branch (large or
  experimental, e.g. a kernel/driver swap, a big Hyprland rework, something
  to trial on one host first), say so and recommend one before starting,
  rather than silently branching or silently using main.

### criticality-shell: main for quick edits, branches for long ones

What a rebuild installs depends on the dotfiles tree: if any tracked file
here has uncommitted changes, Nix copies the working tree, the submodule
checkout (`nix/pkgs/criticality-shell`) as its files stand on disk with
uncommitted edits; if the only change is the submodule pointer, the tree
counts as clean and Nix takes the shell at the commit the dotfiles' HEAD
records. The user rebuilds whenever they like, so that checkout stays on
`main` and stays buildable at every moment.

- Quick edits (a few files, made, checked and committed in one go) go
  straight on `main` in the submodule checkout.
- Anything that leaves the tree mid-change for longer (a workflow, several
  agents, a feature built in layers, anything experimental) goes on its own
  branch in a worktree at `~/Dev/criticality-shell-<branch>`, made with
  `git -C nix/pkgs/criticality-shell worktree add ~/Dev/criticality-shell-<branch> -b <branch>`.
  Point every agent at that worktree, never at the submodule checkout.
  Commit and push the branch as it goes.
- When the branch builds and checks out: rebase it on `main`, fast-forward
  `main` to it, push, bump the pointer here, then remove the worktree and
  delete the branch. History stays linear.
- Experimental branches, or ones the user wants to try first, wait for the
  user before merging. To let them try one, put the submodule checkout on
  it with `git switch --detach <branch>` (only while nothing else is
  mid-change there) and commit the pointer here ("trial"), since a
  pointer-only change is invisible to a rebuild; afterwards merge, or
  `git switch main` and commit the pointer back.

## Settings files

`settings-files/` at the root holds relative links to every settings file
(`shell.json`, `settings.json`) and the markdown in its directory, named
after the file (`shell.config.md`). `.githooks/link-settings-files` makes
them: the git hooks beside it run it after a checkout or merge and before
a commit (which also stages the links), and Home Manager sets
`core.hooksPath` for the checkout (`nix/home/main-user/programs/repo-hooks.nix`).
Don't edit the links by hand; add a settings file and they follow.

## Claude memory

`~/.claude/projects/-home-dylan--dotfiles/memory` is a Home Manager symlink to
`claude/memory/` in this repo, which git-crypt encrypts in commits. The
checkout holds plaintext, so read and write memory normally: no manual
encrypt/decrypt step.

- Memory changes are repo changes: commit and push them like any other.
- Before committing memory, run `git-crypt status claude/memory` and make
  sure every file shows as encrypted. The repo is public.
- If memory files look like binary (starting with `GITCRYPT`), this checkout
  is locked: don't write memory; tell the user to run
  `git-crypt unlock ~/.config/git-crypt/dotfiles.key`.
- Never commit the key or put it anywhere in the repo.
- `private/` is git-crypt encrypted too: `private/shiftlog.json` is the
  shift log's work orders, carried between machines (order
  my2zo2llgm9r4 is to sync it from the shell). `.githooks/check-encrypted`,
  run by the pre-commit and pre-push hooks, refuses a commit or push that
  would put any git-crypt path in plain text.
- The rest of `~/.claude/projects` (conversations, other projects' memory)
  is synced between legion7a and yoga9i by Syncthing over Tailscale
  (`nix/nixos/services/claude-sync.nix`); it skips this memory link, which
  git carries. One machine per conversation at a time, or Syncthing keeps
  `*.sync-conflict-*` copies.
- git can't merge encrypted files: commit memory on one machine before
  changing it on another, and pull before starting work on a machine. If
  `git status -sb` shows this checkout behind origin, suggest pulling before
  writing memory.

### Setting up a machine

Set up since 2026-12-13 (`.gitattributes`, `nix/home/main-user/programs/claude.nix`).
A machine is done when
`readlink -f ~/.claude/projects/-home-dylan--dotfiles/memory` prints
`/home/dylan/.dotfiles/claude/memory`. If it doesn't, walk the user through:

1. Key at `~/.config/git-crypt/dotfiles.key`, mode 600 (backed up in their
   password manager). It's binary: check
   `sha256sum ~/.config/git-crypt/dotfiles.key | cut -c1-16` is
   `ba90791cb8e3372c`.
2. `git pull`, then `git-crypt unlock ~/.config/git-crypt/dotfiles.key`
   (needs a clean working tree).
3. `sudo nixos-rebuild switch --flake ~/.dotfiles/nix#<host>`. Any
   memory the machine already had is moved to `memory.backup` next to the
   link: merge what's worth keeping into `claude/memory/`, then delete it.
