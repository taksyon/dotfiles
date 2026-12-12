{ ... }:

# Logitech wireless receivers and mice: Solaar (GUI + CLI) and the udev
# rules that let it talk to them without root. Used to set things like a
# mouse's report (polling) rate.
{
  hardware.logitech.wireless = {
    enable = true;
    enableGraphical = true;
  };
}
