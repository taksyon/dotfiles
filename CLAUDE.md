<!-- CLAUDE.md -->
# Dotfiles

NixOS + Home Manager flake in `nix/` (see `nix/README.md`), one config per
host in `nix/hosts/` (legion7a, vengeance, yoga9i).

## Commits

Commit directly on `main` and push to origin; don't create a branch first.
Single-user repo with linear history: nothing reviews branches, and NixOS
builds from the working tree with its own rollback, so a branch only adds a
merge step.

- Commit only when asked, never unprompted, even when a change is finished
  and verified. After a change evaluates/builds successfully, offer to commit
  and push it to main.
- Exception: criticality-shell. The flake builds it from the submodule's
  committed tree, so commit and push shell changes (and the pointer bump
  here, with whatever dotfiles changes go with it) once they build and
  check out, without waiting to be asked.
- If a change deserves a branch (large or experimental, e.g. a kernel/driver
  swap, a big Hyprland rework, something to trial on one host first), say so
  and recommend one before starting, rather than silently branching or
  silently using main.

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

- Memory changes are repo changes: include them when the user asks to commit.
- Before committing memory, run `git-crypt status claude/memory` and make
  sure every file shows as encrypted. The repo is public.
- If memory files look like binary (starting with `GITCRYPT`), this checkout
  is locked: don't write memory; tell the user to run
  `git-crypt unlock ~/.config/git-crypt/dotfiles.key`.
- Never commit the key or put it anywhere in the repo.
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
