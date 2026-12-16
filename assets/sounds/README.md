# Sounds

`criticality/` holds the sounds criticality-shell plays in place of its own
(`sounds.directory` in `shell.json` points here). They are cut from the
files under `wav_industrial/` and `wav_cyber/` by `pick-criticality.py`,
which has the table of what stands in for what; only the source files that
table uses are kept. The charger's two (`charger-in`, `charger-out`) are
not cut from a file: the script makes them, a stepped digital tone up or
down.

## Sources

| Files | From | Licence |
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
