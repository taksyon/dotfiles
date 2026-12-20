# nix/nixos/system/users.nix
{
  lib,
  pkgs,
  people,
  ...
}:

{
  # An account for everyone in settings.json (see `people` in flake.nix).
  # Only admins (the owner, and anyone with "admin": true) get sudo. Nobody
  # gets a password from the repo: set one with `sudo passwd <name>` after
  # the switch that adds them.
  users.users = lib.listToAttrs (
    map (
      u:
      lib.nameValuePair u.name {
        isNormalUser = true;
        inherit (u) description;
        extraGroups = [
          "audio"
          "i2c"
          "input"
          "networkmanager"
          "video"
        ]
        ++ lib.optional u.admin "wheel";
        shell = pkgs.zsh;
      }
    ) people
  );

  # Home Manager's dconf step runs at boot before the user session exists. Without this,
  # GIO starts gvfsd, which mounts a crashing FUSE fs at ~/.gvfs (no XDG_RUNTIME_DIR yet)
  # and Thunar keeps landing in it.
  systemd.services = lib.listToAttrs (
    map (
      u:
      lib.nameValuePair "home-manager-${u.name}" {
        environment = {
          GIO_USE_VFS = "local";
          GVFS_DISABLE_FUSE = "1";
        };
      }
    ) people
  );

  programs.zsh.enable = true; # system-wide zsh (login shell, completions for system pkgs)
  environment.pathsToLink = [ "/share/zsh" ]; # lets HM's zsh complete system packages
  programs.ssh.startAgent = true;
  # Passphrase prompt when no terminal is attached (e.g. git push from an
  # editor). The default is x11-ssh-askpass, which looks like Windows 95;
  # ksshaskpass is a Qt dialog that follows the system Qt theme.
  programs.ssh.askPassword = "${pkgs.kdePackages.ksshaskpass}/bin/ksshaskpass";

  security.sudo = {
    enable = true;
    wheelNeedsPassword = true;
  };
}
