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
    };
  };
  home.packages = with pkgs; [
    /*
        (brave.override {
          commandLineArgs = "--force-device-scale-factor=1.25";
        })
    */
    brave
    betterdiscordctl
    discord
    signal-desktop
    telegram-desktop

    qimgv # image viewer
    swayimg
    vlc
    mpv

    # steam
    lutris
    heroic
    mangohud
    gamemode
    wineWow64Packages.stable
    winetricks
    protonup-qt
    cabextract
    inkscape # vector gfx editor

    zip
    unzip
    p7zip
    tree
    fastfetch
    ripgrep
    fd
    fzf
    hyprls
    jq
    direnv # for vscode extension
    btop
    tmux
    tealdeer # Rust impl of tldr package

    gcc
    gdb
    gnumake
    cmake
    meson
    ninja
    pkg-config
    llvmPackages_23.llvm
    # clang
    # clang-tools
    rustup
    go
    lua
    ruby
    python3
    python3Packages.pip
    python3Packages.virtualenv
    python3Packages.black
    python3Packages.isort
    python3Packages.flake8
    python3Packages.mypy
    python3Packages.pylint
    python3Packages.autopep8
    python3Packages.pydocstyle
    nodejs
    yarn
    typescript
    deno
    gopls
    shellcheck

    git-crypt
    # gh: installed via programs.gh in git.nix

    app2unit

    # Misc
    jdk25
    nixfmt
    lua-language-server
    xournalpp
    # node2nix
    prismlauncher
    obsidian # note taking
    yazi
    pulseaudio
    pavucontrol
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
