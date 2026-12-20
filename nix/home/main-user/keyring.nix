# nix/home/main-user/keyring.nix
{ lib, ... }:

{
  # Keep the "login" keyring as the default one.
  #
  # SDDM's PAM stack (pam_gnome_keyring, see nixos/desktop/keyring.nix) only
  # ever unlocks the keyring named "login". If some app finds no default
  # keyring it creates its own (e.g. "Default") with a separate password and
  # makes it the default, so every login ends with an unlock prompt.
  #
  # gnome-keyring reads the default alias from this file at startup and
  # rewrites it when the default changes, so it is written here instead of
  # being a read-only home.file symlink. Any stray keyring still on disk is
  # left alone; delete it in Seahorse once its secrets are no longer needed.
  home.activation.keyringDefault = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    keyrings="$HOME/.local/share/keyrings"
    if [ "$(cat "$keyrings/default" 2>/dev/null)" != "login" ]; then
      run mkdir -p "$keyrings"
      run chmod 700 "$keyrings"
      run sh -c 'printf login > "$1"' _ "$keyrings/default"
    fi
  '';
}
