# nix/home/main-user/programs/zathura.nix
{ ... }:
{
  # zathura dark mode
  xdg.configFile."zathura/zathurarc".text = ''
    # syntax: sh
      set default-bg "#1e1e1e"
      set default-fg "#d4d4d4"
      set recolor "true"
      set recolor-keep "true"
      set recolor-lightcolor "#000000"
      set recolor-darkcolor "#c5c5c5"

      # scrolling (defaults: scroll-step 40, scroll-hstep -1 = same as scroll-step)
      set scroll-step 120
      set scroll-hstep 120
  '';
}
