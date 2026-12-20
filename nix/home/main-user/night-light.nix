# nix/home/main-user/night-light.nix
{ ... }:

# The night light is criticality-shell's now: nightLight in shell.json warms
# the screen through Hyprland's colour transform (hyprsunset, run by the
# shell) from before sunset to after sunrise, where the weather says you are,
# and the control panel holds it on or off and sets the warmth. Its settings
# carry over what gammastep had: 3400 K at night, the evening ramp from
# 150 min before sunset (about gammastep's 20° elevation in winter here) to
# 30 min after it (civil dusk, -6°).
#
# gammastep stays off: two warmers would warm the screen twice.
{
  services.gammastep.enable = false;
}
