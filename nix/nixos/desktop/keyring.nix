# nix/nixos/desktop/keyring.nix
{ pkgs, ... }:

{
  # Secret Service provider (org.freedesktop.secrets) so apps like gh, git
  # credential helpers, VS Code, etc. store secrets encrypted in a keyring
  # instead of plain-text files.
  #
  # The module also adds pam_gnome_keyring to the `login` PAM service, which
  # SDDM pulls in via `substack login` / `session include login`, so the
  # "login" keyring is created and unlocked with your login password.
  # (On the yoga, fingerprint.nix makes sure a typed password reaches it.)
  services.gnome.gnome-keyring.enable = true;

  # gnome-keyring turns on gcr's SSH agent by default, which conflicts with
  # programs.ssh.startAgent (users.nix). Keep the existing OpenSSH agent.
  services.gnome.gcr-ssh-agent.enable = false;

  # GUI to browse / manage stored secrets (also sets SSH_ASKPASS)
  programs.seahorse.enable = true;

  environment.systemPackages = with pkgs; [
    libsecret # `secret-tool` for inspecting / testing the keyring
  ];
}
