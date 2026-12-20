# nix/nixos/system/packages.nix
{ pkgs, ... }:

# System-wide packages: hardware, audio and system administration tools, plus
# core utilities that root and every user should have.
# Per-user apps, CLI and dev tools live in home/main-user/packages.nix.
{
  environment.systemPackages = with pkgs; [
    alsa-ucm-conf
    alsa-utils

    bc
    brightnessctl
    btop
    bzip2

    curl

    dmidecode # https://www.nongnu.org/dmidecode/

    efibootmgr

    file

    gdu # CLI disk visualization tool
    gparted
    gnome.gvfs
    gst_all_1.gstreamer
    gst_all_1.gst-plugins-base
    gst_all_1.gst-plugins-good
    gst_all_1.gst-plugins-bad
    gst_all_1.gst-plugins-ugly

    htop

    i2c-tools
    input-remapper

    kmod

    libinput

    mlocate

    neovim

    openrgb-with-all-plugins

    p7zip
    pavucontrol
    procs
    pulseaudio

    sof-firmware
    sof-tools

    tree

    unzip
    usbutils
    util-linux

    wget

    xdg-utils
    xfce4-settings

    zip
    zstd
  ];

  programs.dconf.enable = true;

  programs.git = {
    enable = true;
    lfs.enable = true;
  };

  programs.java = {
    enable = true;
    package = pkgs.jdk25;
  };

  programs.obs-studio.enable = true;
}
