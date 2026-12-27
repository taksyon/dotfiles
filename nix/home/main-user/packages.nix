# nix/home/main-user/packages.nix
{ config, pkgs, ... }:

{
  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      "text/html" = "firefox.desktop";
      "x-scheme-handler/http" = "firefox.desktop";
      "x-scheme-handler/https" = "firefox.desktop";
      "x-scheme-handler/about" = "firefox.desktop";
      "x-scheme-handler/unknown" = "firefox.desktop";
      "image/png" = "qimgv.desktop";
      "image/jpg" = "qimgv.desktop";
      "image/jpeg" = "qimgv.desktop";
      "image/webp" = "qimgv.desktop";
      "application/pdf" = "firefox.desktop";
      # Markdown opens in the shell's reader (crit-shell read), whose
      # desktop entry comes with the shell's package
      "text/markdown" = "criticality-reader.desktop";
      "text/x-markdown" = "criticality-reader.desktop";
    }
    # Double-clicking an archive opens it in File Roller (installed in
    # nixos/desktop/thunar.nix, where thunar-archive-plugin also uses it).
    // pkgs.lib.genAttrs [
      "application/zip"
      "application/x-tar"
      "application/x-compressed-tar" # .tar.gz
      "application/x-bzip-compressed-tar" # .tar.bz2
      "application/x-xz-compressed-tar" # .tar.xz
      "application/x-zstd-compressed-tar" # .tar.zst
      "application/gzip"
      "application/x-7z-compressed"
      "application/vnd.rar"
      "application/x-rar"
    ] (_: "org.gnome.FileRoller.desktop");
  };
  # Per-user apps, CLI and dev tools.
  # Hardware, audio and system administration tools live in nixos/system/packages.nix.
  home.packages = with pkgs; [
    app2unit
    assimp
    audacity

    bash-language-server
    bat
    bat-extras.core
    betterdiscordctl
    blender
    # brave
    (brave.override {
      commandLineArgs = "--force-device-scale-factor=1.25";
    })

    cabextract
    # cider-2 # Apple Music client, from a hand-downloaded AppImage (pkgs/cider-2.nix).
    # Off for now: its AppImage left the store. To bring it back, run
    # nix-store --add-fixed sha256 cider-v4.0.17-linux-x64.AppImage, then uncomment.
    # clang
    llvmPackages_23.clang-tools
    claude-code
    codex
    cmake
    csharp-ls # C# language server; runs with the dotnet on PATH, which must be 11

    deno
    direnv # for vscode extension
    discord
    dotnet-sdk_11

    eclipses.eclipse-java

    fastfetch
    fd
    font-manager
    fzf

    gamemode
    gcc
    gdb
    # gh: installed via programs.gh in git.nix
    git-crypt
    gnumake
    go
    gopls

    heroic
    hyprls

    imagemagick
    image-roll
    inkscape # vector gfx editor

    jdk25
    jdt-language-server # jdtls
    jq

    kdePackages.kdenlive # video editor
    kitty

    lftp # FTP client
    llvmPackages_23.llvm
    lua
    lua-language-server
    lutris

    mangohud
    marksman # markdown language server
    meshoptimizer
    meson
    moonlight-qt
    mpv

    neocmakelsp # CMake language server (cmake-language-server does not build in nixpkgs)
    nil # nix language server for vscode
    ninja
    nixfmt
    # node2nix
    nodejs

    obsidian # note taking
    onlyoffice-desktopeditors

    photoqt # image viewer
    pkg-config
    prismlauncher
    protonup-qt
    python3
    python3Packages.autopep8
    python3Packages.black
    python3Packages.flake8
    python3Packages.isort
    python3Packages.mypy
    python3Packages.pip
    python3Packages.pydocstyle
    python3Packages.pylint
    python3Packages.python-lsp-server # pylsp
    python3Packages.virtualenv

    qbittorrent
    qimgv # image viewer
    qml-tools # qmlls (QML language server) with hover docs, qmlformat, qmllint (pkgs/)
    quickshell

    ripgrep
    ruby
    rustup

    shellcheck
    signal-desktop
    snapshot
    # steam: installed via programs.steam in nixos/apps/gaming.nix
    swayimg

    taplo # TOML language server
    tealdeer # Rust impl of tldr package
    telegram-desktop
    thunderbird
    tmux
    typescript

    vlc

    winboat
    winetricks
    wineWow64Packages.stable

    xclip
    xournalpp

    yaml-language-server
    yarn
    yazi

    zathura
  ];

  # # For Monado:
  # xdg.configFile."openxr/1/active_runtime.json".source =
  #   "${pkgs.monado}/share/openxr/1/openxr_monado.json";

  # # # For WiVRn v0.22 and below:
  # # xdg.configFile."openxr/1/active_runtime.json".source =
  # #   "${pkgs.wivrn}/share/openxr/1/openxr_wivrn.json";

  # xdg.configFile."openvr/openvrpaths.vrpath".text = ''
  #   {
  #     "config" :
  #     [
  #       "${config.xdg.dataHome}/Steam/config"
  #     ],
  #     "external_drivers" : null,
  #     "jsonid" : "vrpathreg",
  #     "log" :
  #     [
  #       "${config.xdg.dataHome}/Steam/logs"
  #     ],
  #     "runtime" :
  #     [
  #       "${pkgs.opencomposite}/lib/opencomposite"
  #     ],
  #     "version" : 1
  #   }
  # '';

}
