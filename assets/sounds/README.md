<!-- assets/sounds/README.md -->
# Sounds

`criticality/` holds the sounds criticality-shell plays in place of its own
(`sounds.directory` in `shell.json` points here). A file there replaces the
bundled sound of the same name.

[SOUNDS.md](SOUNDS.md) says what each of them is like (measured by
`measure-sounds.py`): read it before giving a new feature a sound.

A sound gets there by hand: it is made, trimmed, and put into
`criticality/` under the shell's name for it. A sound that goes with a
motion (a drawer, a panel, a tray, the bar popouts' glitch, the special
workspace's flap, the dashboard on its rail, the lock's doors, a lever, the
shutter) is cut instead, so that what it hits lands where the motion does:
its full take goes into `recorded/` under the shell's name, and it gets a
row in `trim-motion.py`, whose tables say where each one lands and why.
Change a take or a row and run the script again; with names after it
(`trim-motion.py panel-out panel-in`) it cuts only those. The bay and
launcher sounds are made by hand now and have no row: the old takes
`recorded/launcher-in.wav` and `launcher-out.wav` are left to delete.

Without `--force` the script never writes over a sound it did not make.
`trimmed.json`, beside it and committed with the sounds, records the
sha256 of each file it has written into `criticality/`. A file there that
is neither in the record nor what the script would write (one put there
by hand, say) is left alone, and the script says so in one line, naming
the sound. `trim-motion.py --force lift` writes over that one all the
same, and records it; `--force` with no names does so for every sound.

## Where the older sounds came from

Ten sounds were cut by scripts that are gone now. The scripts and the
recordings are in the repository's history as last kept at commit
0a14557, and the two packs (`wav_industrial/`, `wav_cyber/`) at 676c735.

| Sound | Cut from | Pack |
|---|---|---|
| `key-down`, `passkey` | `wav_industrial/typewriter.wav` | loose files |
| `key-up` | `wav_industrial/mechanical_pack_vol_1/Singles/Single_Mechanical Pack Vol 1_Clockwork Gear_Small_03.wav` | "Mechanical Pack Vol 1" |
| `tick` | `wav_cyber/packsmithy-sfx-sampler/packsmithy-sfx-sampler/mobile-app-ui-keyboard.wav` | Packsmithy SFX sampler |
| `tab` | `wav_cyber/UI_button_sfx_stereo/UI_button14.wav` | "UI button SFX" |
| `tape-seek` | `wav_cyber/packsmithy-sfx-sampler/packsmithy-sfx-sampler/glitch-transitions-digital-tear.wav` | Packsmithy SFX sampler |
| `tape-play` | `wav_industrial/mechanical/mechanical_clicks-02.flac` | "mechanical" |
| `tape-stop` | `wav_industrial/squeakyclick1.wav` | loose files |
| `osd-out`, `osd-in` | `industrial/drawers/467194__thunderquads__drawer-open-close.wav` | freesound.org, by thunderquads |

## Sources

| Was at | From | Licence |
|---|---|---|
| `wav_cyber/packsmithy-sfx-sampler/` | Packsmithy SFX sampler | CC BY 4.0. Credit: Packsmithy (packsmithy.com) |
| `wav_industrial/mechanical_pack_vol_1/` | "Mechanical Pack Vol 1" | not stated in the download |
| `wav_industrial/mechanical/` | "mechanical" (clicks) | not stated in the download |
| `wav_industrial/*.wav` | loose files (squeakyclick, typewriter) | not stated in the download |
| `wav_cyber/UI_button_sfx_stereo/` | "UI button SFX" | not stated in the download |
| `industrial/drawers/` (numbered files) | freesound.org, by the user named in each file (here thunderquads) | each sound's own, on its freesound page (the number is its id) |

The licences marked "not stated" want checking at the page each was
downloaded from; fill them in here.
