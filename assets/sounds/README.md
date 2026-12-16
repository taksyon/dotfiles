# Sounds

`criticality/` holds the sounds criticality-shell plays in place of its own
(`sounds.directory` in `shell.json` points here). They were cut from the
sound packs listed below by `pick-criticality.py`, which has the table of
what stands in for what. The packs themselves are no longer kept here; to
cut the sounds again, put them back first:

    git checkout 676c735 -- assets/sounds/wav_industrial assets/sounds/wav_cyber

The charger's two (`charger-in`, `charger-out`) are not cut from a file:
the script makes them, a stepped digital tone up or down.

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

The licences marked "not stated" want checking at the page each was
downloaded from; fill them in here.

## Samples

`industrial/` (`drawers/`, `gears/`, `locks/`) and `cyber/` hold sample
sounds to choose from, ten each, all synthesised by `make-samples.py`
(nothing cut from a file, so there is no licence to carry). To use one,
copy it into `criticality/` under the name of the shell sound it should
stand in for.
