{ ... }:

# Automatic blue-light filter driven by the sun's position.
#
# gammastep works out the sun's elevation from lat/lon and blends linearly
# between temperature.day and temperature.night as the sun moves from
# elevation-high down to elevation-low. The morning is the same ramp in
# reverse, so the filter fades out as the sun climbs. Because it follows the
# real sun, the ramp moves with the seasons (earlier in winter, later in summer).
#
# The defaults (3° to -6°) make the transition only about 45 min long. Raising
# elevation-high to 20° starts the fade in mid/late afternoon, about 2.5 h
# before sunset in winter and about 3 h in summer, which gives a slow drift.
#
# Check the current state:  gammastep -p -c ~/.config/gammastep/config.ini
{
  services.gammastep = {
    enable = true;

    # Approximate coordinates are fine. Only the sun angle matters, so
    # city-level accuracy is plenty.
    provider = "manual";
    # Boston area
    latitude = 42.4;
    longitude = -71.1;

    temperature = {
      day = 6500; # neutral, no filter
      night = 3400; # warm; lower = more orange (2700 is very warm)
    };

    settings.general = {
      adjustment-method = "wayland";
      fade = 1; # smooth fades when the service starts or stops
      elevation-high = 20; # sun above this: full daytime
      elevation-low = -6; # sun below this (civil dusk): full night
    };
  };
}
