# nix/nixos/desktop/thunar.nix
{ pkgs, ... }:

{
  programs.thunar = {
    enable = true;
    plugins = with pkgs; [
      thunar-archive-plugin
      thunar-volman
      thunar-vcs-plugin # adds git to thunar
      thunar-media-tags-plugin
    ];
  };

  # Archive manager that thunar-archive-plugin hands off to, for the
  # "Extract Here" / "Extract To..." / "Create Archive" context-menu items.
  # Uses libarchive, so it opens zip, tar.*, 7z, rar (read) and more.
  environment.systemPackages = [ pkgs.file-roller ];

  programs.xfconf.enable = true; # settings for thunar?
  services.gvfs.enable = true; # Mount, trash, and other functionalities
  services.tumbler.enable = true; # Thumbnail support for images
}
