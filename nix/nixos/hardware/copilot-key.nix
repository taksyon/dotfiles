# nix/nixos/hardware/copilot-key.nix
{ ... }:

{
  # Copilot key → Ctrl. The key has no keycode of its own: the keyboard sends
  # Super+Shift+F23 (in that order, ~2 ms apart), held for as long as the key
  # is, so keyd catches the three as a chord and holds Ctrl instead.
  #
  # Every keyboard ("*"): only a Copilot key sends that chord within keyd's
  # 50 ms, so others are unaffected but for Shift/Super waiting out that
  # window. keyd grabs them and Hyprland sees "keyd virtual keyboard" instead.
  #
  # Copilot + Super can't work: the firmware's Super is the same left Super,
  # already down, so the kernel drops the real Super press before keyd sees it.
  services.keyd = {
    enable = true;
    keyboards.default = {
      # Not the laptop's extra buttons (Lenovo's side column: performance,
      # audio profile, eye care, star). Their kernel driver reports the ones
      # it has no name for as KEY_UNKNOWN with the scancode beside it, and
      # keyd's virtual keyboard passes on the key but not the scancode, so
      # they could no longer be told apart. There is no Copilot key there.
      # (keyd's id for a device: vendor:product:hash of its name, as
      # `keyd monitor` and the keyd journal print it.)
      ids = [
        "*"
        "-0000:0000:ef47740f" # Ideapad extra buttons
      ];
      settings.main."leftshift+leftmeta+f23" = "layer(control)";
    };
  };
}
