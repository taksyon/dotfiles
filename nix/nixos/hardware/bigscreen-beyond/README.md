# Bigscreen Beyond 2 as a screen

Branch `vr-beyond`. Imported by legion7a and vengeance. Nothing here has
been run with the headset: it was written before it was plugged in.

## What the branch does

- udev rules for the headset's USB interfaces (`35bd:0101`, `:4004`, `:0282`).
- Patches NVIDIA's open kernel module so the headset's compressed (DSC)
  picture isn't rainbow static (`nvidia-bsb-dsc-fix.patch`, for driver 610+).
- Monado as the OpenXR runtime (`../../apps/vr.nix`, now on legion7a too),
  built from Monado's main branch: 25.1.0 segfaults loading current
  SteamVR's Lighthouse driver (`Context::create`), before it reaches the
  headset.
- WayVR, which shows the desktop's screens inside the headset.

## First run

1. `sudo nixos-rebuild switch --flake ~/.dotfiles/nix#<host>` on this branch,
   then reboot (the kernel module changed).
2. Plug the link box into a DisplayPort 1.4 output of the NVIDIA GPU, and
   its USB plugs.
3. `ls /sys/class/drm/` and `cat /sys/class/drm/card*-DP-*/status`: find the
   connector that went `connected`, and which card it is on.
   Hyprland should not list it in `hyprctl monitors all` (it is "non-desktop").
4. `systemctl --user start monado`, then `journalctl --user -u monado -f`.
5. `wayvr`.

## Seen on vengeance (2026-12-18, on main, before switching to this branch)

- The headset enumerates (`35bd:0101` Beyond, `35bd:0202` Bigeye,
  `35bd:0105` audio strap, Valve radios, a Tundra tracker) and its display
  is `card1-DP-1` on the RTX 4090, modes 5088x2544 and 3840x1920.
- Hyprland lists it disabled at 0x0, as expected for a non-desktop screen.
- Monado 25.1.0 crashed in the SteamVR driver. The build from main (this
  branch) builds but has not been run with the headset yet.

## Open questions, in the order they will bite

1. **Tracking with no base stations.** Monado reaches the Beyond through
   SteamVR's Lighthouse driver (`STEAMVR_LH_ENABLE`), so SteamVR has to be
   installed in Steam. With no base stations there is no position, and it is
   not known whether that driver gives rotation from the headset's own
   sensors. If it gives none, the screens are fixed to your face, which is
   usable for one screen but not pleasant. Bigscreen's own "3DoF mode" (a
   screen that stays put as you turn, no base stations) is in their Windows
   utility; the utility runs under Proton, but whether that mode does is not
   documented.
2. **Which GPU legion7a's ports are on.** If the port the headset uses is
   wired to the AMD iGPU, the NVIDIA patch does nothing and the kernel needs
   the AMD patches instead (linked below). Step 3 above answers this.
3. **75 Hz.** The headset comes up at 3840x1920@90. The 5088x2544@75 mode can
   only be switched to from the Windows utility.

## Sources

- https://vronlinux.org/docs/hardware/bigscreen-beyond/ (udev ids, both
  vendors' patches, the utility under Proton)
- https://github.com/triple-groove/nvidia-bsb-dsc-fix (the patch kept here)
- https://github.com/KerseyFabrications/bigscreen-beyond-linux (`beyond_ctl`:
  brightness, fan and LED from Linux; EDID and DSC notes)
- https://store.bigscreenvr.com/blogs/beyond/3dof-mode
