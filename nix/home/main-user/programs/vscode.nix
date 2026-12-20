# nix/home/main-user/programs/vscode.nix
{ pkgs, ... }:
let
  # Qt's QML extension looks for qmlls in the Qt kit's bin dir, but nixpkgs
  # ships it in qtdeclarative rather than qtbase, so it reports "QML language
  # server not found". Bake our wrapped qmlls (pkgs/qml-tools.nix: hover docs)
  # in as the default qt-qml.qmlls.customExePath, which keeps settings.json
  # free of store paths and always in step with the installed qml-tools.
  qt-qml = pkgs.vscode-marketplace.theqtcompany.qt-qml.overrideAttrs (old: {
    nativeBuildInputs = (old.nativeBuildInputs or [ ]) ++ [ pkgs.jq ];
    postInstall = (old.postInstall or "") + ''
      pkg=$out/share/vscode/extensions/theqtcompany.qt-qml/package.json
      jq '.contributes.configuration.properties["qt-qml.qmlls.customExePath"].default = $exe' \
        --arg exe ${pkgs.qml-tools}/bin/qmlls "$pkg" > "$pkg.new"
      mv "$pkg.new" "$pkg"
    '';
  });
in
{
  programs.vscode = {
    enable = true;
    # Run under XWayland: Chromium's Wayland backend always turns the end of a
    # touchpad scroll into a momentum fling (no flag to disable it), so the
    # brief 2-finger scroll before a 3/4-finger gesture is recognised sent the
    # editor flying. The X11 backend has no touchpad fling. Appended after the
    # wrapper's NIXOS_OZONE_WL flags, and an explicit --ozone-platform beats
    # the --ozone-platform-hint=auto those add. Stays sharp thanks to
    # xwayland.force_zero_scaling + Xft.dpi in hypr-user.lua.
    package = pkgs.vscode.override { commandLineArgs = "--ozone-platform=x11"; };

    profiles.default.extensions =
      # Packaged in nixpkgs: preferred, since binaries (language servers,
      # debuggers) are patched to run on NixOS.
      (with pkgs.vscode-extensions; [
        anthropic.claude-code

        # Nix
        arrterian.nix-env-selector
        bbenoist.nix
        brettm12345.nixfmt-vscode
        jnoortheen.nix-ide

        # Shell
        foxundermoon.shell-format
        mads-hartmann.bash-ide-vscode
        timonwong.shellcheck

        # Python
        ms-python.python
        ms-python.vscode-pylance

        # C / C++
        ms-vscode.cmake-tools
        ms-vscode.cpptools
        ms-vscode.cpptools-extension-pack
        xaver.clang-format

        # Rust
        fill-labs.dependi
        rust-lang.rust-analyzer
        tamasfe.even-better-toml

        # Java
        oracle.oracle-java
        redhat.java
        vscjava.vscode-gradle
        vscjava.vscode-java-debug
        vscjava.vscode-java-dependency
        vscjava.vscode-java-pack
        vscjava.vscode-java-test
        vscjava.vscode-maven

        # Lua
        sumneko.lua

        # Web / data formats
        esbenp.prettier-vscode
        ms-vscode.live-server
        pranaygp.vscode-css-peek
        mechatroner.rainbow-csv
        zainchen.json

        # Editor
        asvetliakov.vscode-neovim
        bierner.markdown-preview-github-styles
        ibm.output-colorizer
        kamikillerto.vscode-colorize

        # Themes
        viktorqvarfordt.vscode-pitch-black-theme
      ])
      # Not in nixpkgs: straight from the VS Code Marketplace, via the
      # nix-vscode-extensions overlay (flake input).
      ++ (with pkgs.vscode-marketplace; [
        # Nix
        coopermaruyama.nix-embedded-languages
        pinage404.nix-extension-pack

        # Shell / scripting
        pkgs.vscode-marketplace."0xp".sh-inline-syntax
        beaglefoot.awk-ide-vscode
        jeff-hykin.better-shellscript-syntax
        rpinski.shebang-snippets
        shakram02.bash-beautify

        # Python
        kiidxatlas.python-hover
        mukundan.python-docs

        # C / C++
        ms-vscode.cpp-devtools
        ms-vscode.cpptools-themes

        # Rust
        pkgs.vscode-marketplace."1yib".rust-bundle
        dustypomerleau.rust-syntax
        jscearcy.rust-doc-viewer

        # Java
        richardwillis.vscode-gradle-extension-pack
        youmaycallmev.vscode-java-saber

        # QML (quickshell)
        theqtcompany.qt-core
        qt-qml

        # Web / data formats
        joy-yu.css-snippets
        darkriszty.markdown-table-prettify

        # Editor
        brunnerh.insert-unicode
        edwinkofler.vscode-assorted-languages
        michelemelluso.code-beautifier
        ms-vscode.remote-repositories
        royaction.color-manager
        sleistner.vscode-fileutils

        # Themes
        allan-carlos.night-rainbow
        darkterroryoukai.nuefication
        hipstersmoothie-public.github-dark-high-contrast
        janw4ld.lambda-black
        jinorkrishnan.yellow-delight-high-contrast
        philsinatra.popping-and-locking-vscode-black
        ramonjaspers.neon-vommit-extra-dark
        sebdev.neon-phantom
        taksyon.criticality-theme
        thomas-fazzari.vscode-edgerunners
      ]);
  };

}
