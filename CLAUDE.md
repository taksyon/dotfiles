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
- If a change deserves a branch (large or experimental, e.g. a kernel/driver
  swap, a big Hyprland rework, something to trial on one host first), say so
  and recommend one before starting, rather than silently branching or
  silently using main.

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
