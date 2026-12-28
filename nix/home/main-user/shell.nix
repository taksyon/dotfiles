# nix/home/main-user/shell.nix
{
  config,
  osConfig,
  lib,
  pkgs,
  livePath,
  dotfilesDir,
  user,
  ...
}:

{
  # foot
  programs.foot = {
    enable = true;
    # theme = "selenized-black";

    settings = {
      main = {
        # mkDefault so a host can override it (vengeance does).
        font = lib.mkDefault "Hack Nerd Font Mono:size=10";
        dpi-aware = "yes";
        pad = "10x10";
      };
      colors-dark = {
        alpha = 0.85;
        background = "000000";
      };
      cursor = {
        style = "underline";
        blink = "yes";
      };
      scrollback = {
        lines = 10000;
        # foot's default. Touchpad scroll reaches foot windows unscaled (a
        # Hyprland rule in programs/hyprland/conf/input.lua), so this alone sets the
        # scrollback speed; it doesn't apply to TUI apps (yazi, nvim).
        multiplier = 3.0;
      };
    };
  };

  # zsh
  programs.zsh = {
    enable = true;
    enableCompletion = true;
    autosuggestion.enable = true; # grey inline suggestions from history (→ to accept)
    syntaxHighlighting.enable = true; # commands turn green/red as you type

    history = {
      size = 10000;
      save = 10000;
      ignoreDups = true;
      ignoreSpace = true; # prefix a command with a space to keep it out of history
      share = true; # share history between open terminals
    };

    oh-my-zsh = {
      enable = true;
      theme = ""; # prompt comes from starship below
      plugins = [
        "git" # g*, gst, gco, gp... aliases
        "sudo" # press Esc twice to prefix the last command with sudo
        "colored-man-pages"
      ];
    };

    shellAliases = {
      #━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
      javadocs = "javadoc -d ./docs -sourcepath . *.java";
      fetch = "fastfetch";
      ip = "ip -c"; # -c = colorize
      nmcli = "nmcli --colors yes -p -m tabular";
      lsblk = "lsblk -o NAME,LABEL,FSTYPE,FSUSE%,SIZE,MOUNTPOINT,UUID";

      ll = "ls -l";
      la = "ls -la";
      windows = "sudo strings /sys/firmware/acpi/tables/MSDM";

      # local LLM server at http://localhost:8080. yoga9i has 30 GB of memory
      # in all and the 35B's files are 33 GB, so it gets the 9B
      qwen =
        if osConfig.networking.hostName == "yoga9i" then
          "llama-server -hf unsloth/Qwen3.5-9B-GGUF:Q4_K_M -ngl 99 -c 32768"
        else
          "llama-server -hf ggml-org/Qwen4-35B-A3B-GGUF:Q4_K_M -ngl 99 --n-cpu-moe 32 -c 16384";
      #━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
    }
    # editing the dotfiles: the owner's, whose checkout it is
    // lib.optionalAttrs user.owner {
      aliases = "nvim ${livePath ./shell.nix}";
      dots = "nvim ${dotfilesDir}/";
      # switch this host to the flake as it stands in the checkout
      rebuild = "sudo nixos-rebuild switch --flake ${dotfilesDir}/nix#${osConfig.networking.hostName}";
    };

    # Power another machine off or restart it over SSH: `remote-poweroff
    # legion7a`, `remote-reboot vengeance`. Without a terminal on the far
    # side systemctl can't ask for the password ("Interactive authentication
    # required"); -t gives it one, so polkit asks there. The connection drops
    # as the machine goes down: that is ssh's exit 255, not a failure.
    initContent = ''
      remote-poweroff() { ssh -t "''${1:?usage: remote-poweroff <host>}" systemctl poweroff; }
      remote-reboot() { ssh -t "''${1:?usage: remote-reboot <host>}" systemctl reboot; }

      # Starship skips the Linux console (TERM=linux), so draw the same
      # prompt by hand there: bold cyan directory (last 4 parts), newline,
      # bold "$" in green, or red after a failed command.
      if [[ "$TERM" == "linux" ]]; then
        PROMPT="%B%F{cyan}%4~%f%b"$'\n'"%B%(?.%F{green}.%F{red})\$%f%b "
      fi
    '';
  };

  # prompt
  programs.starship = {
    enable = true;
    enableZshIntegration = true;
    settings = {
      add_newline = false;
      character = {
        success_symbol = "[\\$](bold green)";
        error_symbol = "[\\$](bold red)";
      };
      directory.truncation_length = 4;
      cmd_duration.min_time = 2000; # show runtime for commands over 2s
      # right prompt: when each prompt was drawn, in light blue (hex, so it
      # doesn't follow the terminal palette's "blue")
      right_format = "$time";
      time = {
        disabled = false;
        time_format = "%H:%M:%S";
        format = "[$time]($style)";
        style = "#87cefa";
      };
    };
  };
}
