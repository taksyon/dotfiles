<!-- assets/sounds/README.md -->
# Sounds

`criticality/` holds the sounds criticality-shell plays in place of its own
(`sounds.directory` in `shell.json` points here). They were cut from the
sound packs listed below by `pick-criticality.py`, which has the table of
what stands in for what. The packs themselves are no longer kept here; to
cut the sounds again, put them back first:

    git checkout 676c735 -- assets/sounds/wav_industrial assets/sounds/wav_cyber

Recorded by hand, not cut by a script (so the scripts leave them alone):
the charger's two (`charger-in`, `charger-out`), the power modes'
(`power-saver`, `power-balanced`, `peaking-boost`) and the toasts'
(`toast-info`, `toast-ok`, `toast-warn`). The shell plays the charger's
when the power mode changes with the charger.

The recorded sounds that go with a motion (drawers, panels, trays, the bar
popouts' glitch, the special workspace's flap, the SCRAM guard's lift and
drop, the lock's doors, levers, the shutter) are cut from the full takes
in `recorded/` by `trim-motion.py`, so that what each hits lands where its
motion does in the shell; its table says where each one lands and why.
Change a take in `recorded/` (or the table) and run it again; a script
above that writes one of those names wants `trim-motion.py` run after it.
It takes names (`trim-motion.py panel-out panel-in`) to cut only those.
The generated takes are in `recorded/` too: the panels' pair, which end
on their stop, and the calculator's and the launcher's pairs, each a run
of hiss with no hit, which the script fits to the stroke's curve (as loud
at each moment as the panel is fast; the launcher's follows its rail,
with the beat before the lock and the last step home).

## Sources

| Was at | From | Licence |
|---|---|---|
| `wav_industrial/100-CC0-wood-metal-SFX/` | "100 CC0 wood & metal SFX" | CC0 |
| `wav_cyber/packsmithy-sfx-sampler/` | Packsmithy SFX sampler | CC BY 4.0. Credit: Packsmithy (packsmithy.com) |
| `wav_industrial/mechanical_pack_vol_1/` | "Mechanical Pack Vol 1" | not stated in the download |
| `wav_industrial/mechanical/` | "mechanical" (buzzer, clicks) | not stated in the download |
| `wav_industrial/*.wav` | loose files (clank, lightclunk, squeakyclick, typewriter) | not stated in the download |
| `wav_cyber/UI_button_sfx_stereo/` | "UI button SFX" | not stated in the download |
| `wav_cyber/ui_sci-fi_sfxs_confirm_pack_vol_1/` | "UI Sci-Fi SFXs Confirm Pack Vol 1" | not stated in the download |

| `industrial/machine/` | disc drive recordings; cut into the panel sounds by `cut-machine.py` | not stated in the download |
| `industrial/drawers/`, `gears/`, `locks/` (numbered files) | freesound.org, by the user named in each file. `make-drop.py` mixes the dashboard's drop from three: echocinematics (the large drawer on metal tracks), thunderquads (the slam under its stop) and soundsofthemachine (the lever that lets it go). `make-panels.py` cuts each panel's own pair (`launcher-`, `controls-`, `calculator-`, `chrono-`, `osd-` `out`/`in`) from realsquink (a desk drawer), thunderquads, soundsofthemachine (levers, a crank's ratchet), mihacappy (a gear train) and vurca (a clock's gears) | each sound's own, on its freesound page (the number is its id) |
| `industrial/drawers/metal_cash_register_drawer_inAndOut.wav` | not known; the calculator's pair in `make-panels.py` | not stated in the download |
| `nuclear-power-plant/` | freesound.org, by the user named in each file: dayvonjersen, electroviolence, anthonychan0, jeremysykes, rene, krokulator, ironcross32, blondpanda, qvantor; cut into the horn, radiation alert, lamp test, hold buttons, power-on, charger, USB and refused-password sounds by `cut-nuclear.py` | each sound's own, on its freesound page (the number is its id) |
| `UI/` (numbered files) | freesound.org, by the user named in each file: paep3nguin, plasterbrain, lilmati, quienley, hotpin7; cut into the toasts, notifications, pings, horn and battery sounds by `cut-ui.py` | each sound's own, on its freesound page (the number is its id) |
| `UI/UI_*-credit-Rescopic-Sound.mp3` | Rescopic Sound | credit asked for in the name; terms not stated in the download |
| `UI/UI_2.wav` | not known | not stated in the download |

The licences marked "not stated" want checking at the page each was
downloaded from; fill them in here.

## Samples

`cyber/` holds sample sounds synthesised by `make-samples.py` (nothing cut
from a file, so there is no licence to carry). To use one, copy it into
`criticality/` under the name of the shell sound it should stand in for.
