<!-- assets/sounds/SOUNDS.md -->

# What each sound is like

One entry for each of the 93 sounds in `criticality/`, the folder
criticality-shell plays from (`sounds.directory`): what it measures as and what
it most resembles. It is here so that a new feature can be given a sound that
fits in, by someone (Claude, an agent) who cannot hear them.

**The descriptions come from measuring the waveforms, not from listening.**
`measure-sounds.py`, beside this file, made the numbers on 2026-12-30; the words
were written from the numbers. Where one reads wrong to the ear, the ear is
right: correct the line.

## Choosing a sound for something new

1. Say what the feature does in a few words (a panel slides out, a list is
   ticked, a thing is refused), and find the family below whose keywords match.
2. Within the family pick by **length** (the sound should be about as long as
   the motion, and never much longer) and by **loudness** (next section).
3. Give the feature its own name and fall back to the sound picked:
   `Sounds.pick("<feature>-out", "calculator-out")`. The user can then drop a
   file of that name into `criticality/` without the code changing. A name that
   is new goes into `Sounds.optional` in the shell.
4. A pair that goes out and comes back uses a pair: `-out` with `-in`, `-grid`
   with `-list`. Rising or brightening is out or open; falling or cut short is
   in or closed.
5. Chimes, alarms and buzzers say something to the user. Never use them for
   motion, and never an alarm for a routine event.
6. Nothing fits: say so and leave it silent or on a quiet placeholder (`tick`,
   `calculator-out`). Do not pick at random.

## Loudness

The files differ by almost 40 dB, and nothing evens them out when they are
played. A sound two tiers louder than what is heard around it will stand out as
wrong whatever it sounds like, which is what was wrong with `servo` on the
settings panels. Match the tier of the sounds a feature sits among, or turn a
louder one down where it is played (`Sounds.play(name, 0.5)`).

| Tier       | Loudest 300 ms  | Sounds                                                                                                                                                                                                                                                                                                                                |
| ---------- | --------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| very quiet | under -42 dBFS  | `tick`, `calculator-in`, `chrono-in`, `rack-list`, `launcher-in`, `launcher-out`, `settings-panels-in`, `settings-panels-out`, `key-up`, `key-down`, `calculator-out`, `chrono-out`, `rack-grid`, `osd-in`, `passkey`                                                                                                                 |
| quiet      | -42 to -34 dBFS | `osd-out`, `shutter`, `lamp-test`, `panel-in`, `lift`, `scram-guard-close`, `bar-out`, `panel-out`, `tab`, `wallpaper-set`, `glitch`, `bay-out`, `drop`, `bay-in`, `controls-in`                                                                                                                                                      |
| medium     | -34 to -24 dBFS | `scram-guard-open`, `bar-in`, `popout-swap`, `dismiss`, `lap`, `charger-out`, `controls-out`, `flap`, `notify`, `tape-stop`, `bell`, `peaking-boost`, `power-balanced`, `tray-in`, `frame-out`, `lever-on`, `tape-seek`, `tray-out`, `lever-off`, `reset`, `ack`, `servo`, `freeze`, `open-folder`, `popout-move`, `tick2`            |
| loud       | -24 to -15 dBFS | `charger-in`, `power-on`, `tape-play`, `hold-charge`, `bar-swing`, `frame-in`, `hold-fire`, `toast-error`, `battery-critical`, `timer`, `drawer-in`, `toast-ok`, `door-open`, `rod-scram`, `osk-drag`, `copy`, `board-wake`, `battery-low`, `hold-drain`, `map-in`, `rod-in`, `alarm`, `lockout`, `auth-ok`, `advisory`, `door-close` |
| very loud  | over -15 dBFS   | `map-out`, `door-slam`, `usb-in`, `toast-info`, `rad-alert`, `auth-fail`, `scram`, `usb-out`, `power-saver`, `toast-warn`, `bar-carry`                                                                                                                                                                                                |

The figures are plain level, not weighted for hearing. A deep sound (Low near 1
in the measurements: `map-out`, `bar-carry`, `toast-warn`, `power-saver`) sounds
quieter than its number says, and a laptop's speakers hardly play it at all; a
bright or mid-pitched one (`servo`, `rad-alert`, `lockout`, `auth-fail`) sounds
every bit as loud as its number.

Interface motion (panels, trays, plates) is in the two quiet tiers. The loud
tiers are events that should be noticed: alarms, power, doors, the SCRAM.

## The same file under several names

- `calculator-in`, `chrono-in`, `rack-list`
- `calculator-out`, `chrono-out`, `rack-grid`
- `launcher-in`, `settings-panels-in`
- `launcher-out`, `settings-panels-out`
- `open-folder`, `popout-move`

## The families

### Clicks and ticks

A key, a step, a small thing set or snapped. Under half a second, mostly very
quiet.

| Sound               | Length | Loudness         | What it is like                                                       | Keywords                                 |
| ------------------- | ------ | ---------------- | --------------------------------------------------------------------- | ---------------------------------------- |
| `key-down`          | 0.35 s | very quiet (-44) | A crisp, tiny, very high click that starts at once.                   | click, key, press, crisp, tiny           |
| `key-up`            | 0.47 s | very quiet (-45) | A tiny high tick, softer than key-down.                               | tick, key, release, tiny                 |
| `lap`               | 0.40 s | medium (-32)     | A thin, very high blip.                                               | blip, lap, mark, thin, high              |
| `passkey`           | 0.10 s | very quiet (-42) | A tenth of a second: a tiny typewriter tick.                          | tick, type, key, tiny                    |
| `scram-guard-close` | 0.12 s | quiet (-38)      | A small, bright plastic snap, a tenth of a second.                    | snap, plastic, cover, close, small       |
| `scram-guard-open`  | 0.27 s | medium (-34)     | A bright plastic flip: two small clicks.                              | flip, plastic, cover, open, double click |
| `shutter`           | 0.31 s | quiet (-40)      | A camera shutter: a bright click with a quick flutter.                | shutter, camera, click, capture          |
| `tab`               | 0.08 s | quiet (-38)      | A very short clean blip, starting at once.                            | blip, tab, tick, switch page, UI         |
| `tick`              | 0.07 s | very quiet (-50) | The faintest tick, under a tenth of a second. The quietest file here. | tick, faint, step, detent                |

### Switches

A lever or toggle thrown: a hard clack.

| Sound       | Length | Loudness     | What it is like                                                     | Keywords                          |
| ----------- | ------ | ------------ | ------------------------------------------------------------------- | --------------------------------- |
| `lever-off` | 0.17 s | medium (-26) | A sharp switch clack, bright with a low body, a sixth of a second.  | switch, lever, clack, toggle, off |
| `lever-on`  | 0.12 s | medium (-27) | A sharp switch clack, a little shorter and brighter than lever-off. | switch, lever, clack, toggle, on  |

### Soft swishes (the futuristic UI sounds)

Something small sliding out or tucking away, with no mechanism heard. The
quietest moving sounds, and the user's choice for panels since 2026-12-30.

| Sound                 | Length | Loudness         | What it is like                                                                    | Keywords                                         |
| --------------------- | ------ | ---------------- | ---------------------------------------------------------------------------------- | ------------------------------------------------ |
| `calculator-in`       | 0.28 s | very quiet (-47) | A very quiet brushed swish that builds and is cut: something tucked away.          | swish, soft, close, tuck, reverse, futuristic UI |
| `calculator-out`      | 0.32 s | very quiet (-43) | A very quiet puff of soft noise that starts at once and fades, brightening.        | swish, soft, open, puff, futuristic UI           |
| `chrono-in`           | 0.28 s | very quiet (-47) | Same file as calculator-in.                                                        | swish, soft, close, tuck, futuristic UI          |
| `chrono-out`          | 0.32 s | very quiet (-43) | Same file as calculator-out.                                                       | swish, soft, open, puff, futuristic UI           |
| `launcher-in`         | 0.43 s | very quiet (-47) | A very quiet, soft mid-pitched blip with a hint of tone: a small machine settling. | soft, blip, close, futuristic UI, whirr          |
| `launcher-out`        | 0.47 s | very quiet (-47) | A very quiet soft swish that falls slightly.                                       | soft, swish, open, futuristic UI                 |
| `rack-grid`           | 0.32 s | very quiet (-43) | Same file as calculator-out.                                                       | swish, soft, open, puff, futuristic UI           |
| `rack-list`           | 0.28 s | very quiet (-47) | Same file as calculator-in.                                                        | swish, soft, close, tuck, futuristic UI          |
| `settings-panels-in`  | 0.43 s | very quiet (-47) | Same file as launcher-in.                                                          | soft, blip, close, futuristic UI, whirr          |
| `settings-panels-out` | 0.47 s | very quiet (-47) | Same file as launcher-out.                                                         | soft, swish, open, futuristic UI                 |

### Slides

A panel or tray on rails: short, with a little weight or ratchet.

| Sound         | Length | Loudness     | What it is like                                               | Keywords                           |
| ------------- | ------ | ------------ | ------------------------------------------------------------- | ---------------------------------- |
| `panel-in`    | 0.29 s | quiet (-39)  | A quarter-second slide that builds and stops: a short thup.   | slide, panel, close, thup, short   |
| `panel-out`   | 0.24 s | quiet (-38)  | A quarter-second slide, low and heavy, that builds and stops. | slide, panel, open, thump, short   |
| `popout-swap` | 0.41 s | medium (-33) | A soft mid swish that falls, 0.4 s.                           | swish, swap, change, soft          |
| `tray-in`     | 0.33 s | medium (-28) | A short ratchety slide with a note in it, falling.            | ratchet, slide, tray, close, short |

### Zips

Something leaving quickly, or flicked out: thin and bright.

| Sound      | Length | Loudness     | What it is like                                      | Keywords                             |
| ---------- | ------ | ------------ | ---------------------------------------------------- | ------------------------------------ |
| `dismiss`  | 0.44 s | medium (-32) | A thin high zip that climbs out of hearing.          | zip, swipe away, dismiss, high, thin |
| `tray-out` | 0.20 s | medium (-27) | A short bright zip that builds, a fifth of a second. | zip, bright, tray, open, short       |

### Air

Pneumatic puffs and hisses, very high and quiet.

| Sound     | Length | Loudness         | What it is like                           | Keywords                          |
| --------- | ------ | ---------------- | ----------------------------------------- | --------------------------------- |
| `bay-in`  | 0.73 s | quiet (-36)      | A thin, very high hiss, like air let out. | hiss, pneumatic, air, thin, close |
| `bay-out` | 0.56 s | quiet (-37)      | A thin, very high hiss, steady and short. | hiss, pneumatic, air, thin, open  |
| `osd-in`  | 0.40 s | very quiet (-42) | A thin, very high puff of air.            | puff, air, thin, hide             |
| `osd-out` | 0.38 s | quiet (-41)      | A thin, very high puff of air.            | puff, air, thin, show             |

### Whooshes

Something travelling a distance: longer, airy, rising for out and falling for
in.

| Sound          | Length | Loudness     | What it is like                                                    | Keywords                                          |
| -------------- | ------ | ------------ | ------------------------------------------------------------------ | ------------------------------------------------- |
| `bar-in`       | 0.41 s | medium (-34) | A short airy hiss that falls in pitch, with a faint tone in it.    | whoosh, air, slide in, falling, soft              |
| `bar-out`      | 0.46 s | quiet (-38)  | A short airy hiss that rises and builds towards its end.           | unsheathing, whoosh, air, slide out, rising, soft |
| `controls-in`  | 1.07 s | quiet (-35)  | A long bright whoosh that falls away and ends on a soft low tone.  | whoosh, long, falling, close, air, digital UI     |
| `controls-out` | 0.69 s | medium (-32) | A bright, noisy whoosh of air.                                     | whoosh, bright, open, air, sweep                  |
| `open-folder`  | 1.02 s | medium (-24) | A second-long low whoosh that starts with a bright edge and sinks. | whoosh, low, open, sink, travel                   |
| `popout-move`  | 1.02 s | medium (-24) | Same file as open-folder.                                          | whoosh, low, travel, move                         |

### Motors and servos

A mechanism heard working: a pitch that holds, with flutter.

| Sound       | Length | Loudness       | What it is like                                                                                                                                         | Keywords                                      |
| ----------- | ------ | -------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------- | --------------------------------------------- |
| `bar-carry` | 2.06 s | very loud (-9) | Two seconds of very deep hum that swells and eases, made to loop. The loudest file here.                                                                | magnetic, hum, drone, loop, motor, held, deep |
| `bar-swing` | 0.54 s | loud (-22)     | Half a second of low steady tone, swinging magnetic sound.                                                                                              | magnetic, turn, swing, low thrum              |
| `drawer-in` | 0.53 s | loud (-20)     | Half a second of low motor thrum with a clear flutter.                                                                                                  | motor, thrum, retract, drawer, low            |
| `frame-in`  | 0.75 s | loud (-21)     | A steady low hum for three quarters of a second.                                                                                                        | servo, hum, fold, low, steady                 |
| `frame-out` | 0.58 s | medium (-28)   | A low motor that steps through a few pitches and builds to its end.                                                                                     | motor, wind up, stepped, low, unfold          |
| `servo`     | 0.47 s | medium (-25)   | A mid-pitched servo whirr that starts at once and holds level for half a second, its pitch wobbling a little. About 22 dB louder than the soft swishes. | servo, motor, whirr, mechanical, travel       |

### Rumbles

Deep, pitchless or sub-bass: weight moving, a zoom, a drag.

| Sound      | Length | Loudness        | What it is like                                                 | Keywords                              |
| ---------- | ------ | --------------- | --------------------------------------------------------------- | ------------------------------------- |
| `freeze`   | 0.66 s | medium (-24)    | A steady low rumble with no pitch.                              | rumble, low, hold, freeze, sub        |
| `map-in`   | 0.61 s | loud (-17)      | A pure sub-bass whoomp, 0.6 s.                                  | whoomp, sub-bass, zoom in, deep       |
| `map-out`  | 0.61 s | very loud (-15) | A pure sub-bass whoomp, 0.6 s.                                  | whoomp, sub-bass, zoom out, deep      |
| `osk-drag` | 2.02 s | loud (-19)      | Two seconds of low rolling rumble with no pitch, made to loop.  | rumble, roll, drag, loop, low         |
| `rod-in`   | 1.39 s | loud (-17)      | A deep, long rumble with no pitch that sinks lower: hydraulics. | hydraulic, rumble, deep, insert, long |

### Heavy machinery

Doors and drops: long, loud, many parts.

| Sound        | Length | Loudness        | What it is like                                                            | Keywords                                     |
| ------------ | ------ | --------------- | -------------------------------------------------------------------------- | -------------------------------------------- |
| `door-close` | 1.15 s | loud (-16)      | A heavy door rolling shut: a second of rattle and rumble ending in clunks. | door, heavy, mechanical, roll, clunk, shut   |
| `door-open`  | 1.15 s | loud (-20)      | A heavy door rolling open: a second of steady mechanical rattle.           | door, heavy, mechanical, roll, ratchet, open |
| `door-slam`  | 0.64 s | very loud (-14) | A heavy, low slam.                                                         | slam, thud, heavy, impact, shut              |
| `rod-scram`  | 0.88 s | loud (-19)      | A solid block of sound that drops from the middle range to the bottom.     | drop, rush, fall, heavy, emergency           |

### Thumps

One thing landing, stamped or let go.

| Sound         | Length | Loudness        | What it is like                                                        | Keywords                              |
| ------------- | ------ | --------------- | ---------------------------------------------------------------------- | ------------------------------------- |
| `copy`        | 0.48 s | loud (-19)      | A short low buzz-thud with a strong flutter. Loud for what it is.      | thud, buzz, low, stamp, blip          |
| `drop`        | 0.41 s | quiet (-36)     | A soft thunk with a little pitch to it, starting at once.              | thunk, set down, drop, soft, land     |
| `hold-fire`   | 0.47 s | loud (-21)      | A short burst that starts bright and collapses to a low thump.         | discharge, release, zap, fire, impact |
| `lift`        | 0.45 s | quiet (-38)     | A soft, short pluck or scrape in the middle range.                     | lift, pick up, pluck, soft            |
| `tape-play`   | 0.43 s | loud (-22)      | A tape deck engaging: a noisy low clunk that starts at once.           | clunk, tape, engage, play, start      |
| `toast-error` | 0.87 s | loud (-21)      | Two low thuds and then a tone above them.                              | error, thud, low, fault, tone         |
| `toast-info`  | 1.15 s | very loud (-13) | A low soft boom in two pulses.                                         | boom, low, info, soft, pulse          |
| `toast-warn`  | 1.15 s | very loud (-11) | A low throb that swells, with a flutter. The second loudest file here. | throb, warning, low, swell            |

### Flutters and ratchets

A run of quick pulses.

| Sound           | Length | Loudness     | What it is like                                                                | Keywords                             |
| --------------- | ------ | ------------ | ------------------------------------------------------------------------------ | ------------------------------------ |
| `flap`          | 0.43 s | medium (-31) | Three quick flutters, bright, like a vane or a split-flap card.                | flutter, flap, card, vane, quick     |
| `peaking-boost` | 2.06 s | medium (-29) | Two seconds of bright crackle: nine or so bursts, like a counter ticking fast. | crackle, geiger, bursts, boost, long |
| `tape-stop`     | 0.32 s | medium (-30) | A stutter of three pulses: a ratchet coming to rest.                           | stutter, ratchet, stop, halt         |

### Digital

Glitches, tears and sweeps with nothing mechanical in them.

| Sound            | Length | Loudness     | What it is like                                                             | Keywords                                       |
| ---------------- | ------ | ------------ | --------------------------------------------------------------------------- | ---------------------------------------------- |
| `glitch`         | 0.39 s | quiet (-37)  | A very high digital fizz that builds.                                       | glitch, static, fizz, digital, high            |
| `power-balanced` | 0.77 s | medium (-28) | A bright sweep down from the top of hearing, with a high tone that builds.  | sweep, sci-fi, descending, mode change, bright |
| `tape-seek`      | 0.28 s | medium (-27) | A quarter second of level, pitchless band noise: a scrub or a digital tear. | scrub, tear, seek, glitch, skip                |

### Risers

Something building up.

| Sound           | Length | Loudness    | What it is like                                                 | Keywords                              |
| --------------- | ------ | ----------- | --------------------------------------------------------------- | ------------------------------------- |
| `hold-charge`   | 1.43 s | loud (-22)  | A riser: a second and a half that grows all the way to its end. | charge, riser, build, hold, wind up   |
| `wallpaper-set` | 0.80 s | quiet (-38) | A soft shimmer that rises and builds over most of a second.     | shimmer, riser, fade in, soft, rising |

### Power

Power arriving, settling or running down: hums that change pitch.

| Sound         | Length | Loudness        | What it is like                                                    | Keywords                                     |
| ------------- | ------ | --------------- | ------------------------------------------------------------------ | -------------------------------------------- |
| `board-wake`  | 1.07 s | loud (-19)      | A deep sub-bass swell that takes over half a second to arrive.     | power up, swell, sub-bass, wake, boot        |
| `charger-in`  | 2.54 s | loud (-23)      | A bright click, then a low hum that settles over two seconds.      | plug in, click, hum, power, connect          |
| `charger-out` | 1.47 s | medium (-32)    | A small hit with a long, faint, bright tail.                       | unplug, click, airy tail, disconnect         |
| `hold-drain`  | 1.22 s | loud (-17)      | A low tone falling in three steps: something running down.         | power down, drain, falling, cancel, low      |
| `power-saver` | 2.85 s | very loud (-12) | Nearly three seconds of deep drone sinking out of hearing.         | power down, drone, long, deep, sink          |
| `scram`       | 1.38 s | very loud (-13) | A big power-down: two hits and a bass tone falling out of hearing. | shutdown, slam, falling bass, emergency, big |
| `usb-in`      | 1.23 s | very loud (-14) | A low hum that steps up a note: something connected.               | connect, hum, rising, low, attach            |
| `usb-out`     | 1.11 s | very loud (-12) | A low hum that drops and comes back higher: something taken away.  | disconnect, hum, falling, low, detach        |

### Hum

A steady electrical tone.

| Sound       | Length | Loudness    | What it is like                                          | Keywords                            |
| ----------- | ------ | ----------- | -------------------------------------------------------- | ----------------------------------- |
| `lamp-test` | 3.19 s | quiet (-39) | Three seconds of steady electrical hum, quiet and level. | hum, electrical, steady, long, buzz |

### Chimes and melodies

Notes: something said to the user (done, ready, a message). Not for motion.

| Sound      | Length | Loudness     | What it is like                                                                          | Keywords                                   |
| ---------- | ------ | ------------ | ---------------------------------------------------------------------------------------- | ------------------------------------------ |
| `ack`      | 0.82 s | medium (-25) | A soft two-note chime, a high pure tone stepping down to a low one, with a gentle start. | chime, acknowledge, confirm, gentle, tonal |
| `auth-ok`  | 0.69 s | loud (-16)   | Three rising notes, bright and clean.                                                    | arpeggio, success, unlock, rising, melody  |
| `bell`     | 1.05 s | medium (-29) | A soft low chord that rings for a second.                                                | bell, chord, chime, soft, ring             |
| `notify`   | 0.79 s | medium (-30) | A clean two-note ding, the second note lower, starting at once.                          | ding, notify, two notes, clean, message    |
| `power-on` | 0.72 s | loud (-22)   | A low start-up figure: six quick notes rising in two steps.                              | start up, arpeggio, low, power on, melody  |
| `reset`    | 1.02 s | medium (-26) | Three pure notes rising over a second.                                                   | reset, ready, rising, three notes, tone    |
| `tick2`    | 0.46 s | medium (-24) | Not a tick: a buzzy low blip falling through three notes, half a second, fairly loud.    | blip, buzzy, falling, low notes            |
| `toast-ok` | 0.57 s | loud (-20)   | A bright three-note ding that dies away quickly.                                         | ding, success, bright, three notes, done   |

### Alarms

Attention wanted. Never for motion or for a routine event.

| Sound              | Length | Loudness        | What it is like                                                               | Keywords                                    |
| ------------------ | ------ | --------------- | ----------------------------------------------------------------------------- | ------------------------------------------- |
| `advisory`         | 0.83 s | loud (-16)      | A two-tone beeper: a note and its octave below, back and forth three times.   | beeper, alert, warble, two-tone, attention  |
| `alarm`            | 0.98 s | loud (-17)      | A low horn that swells in over half a second, a deep hum under a steady tone. | klaxon, horn, alarm, swell, low             |
| `battery-critical` | 0.90 s | loud (-20)      | Three urgent notes, the last one high, with a bright edge.                    | alert, urgent, melody, three notes, warning |
| `battery-low`      | 1.00 s | loud (-18)      | A slow low melody that climbs a little and falls back.                        | warning, melody, low, falling, caution      |
| `rad-alert`        | 0.77 s | very loud (-13) | A sharp pure beep with a high chirp in the middle.                            | alarm, beep, chirp, sharp, urgent           |
| `timer`            | 0.47 s | loud (-20)      | Alarm-clock pips: a high tone pulsing ten times a second, growing.            | pips, beeping, timer, alarm clock, pulse    |

### Buzzers

Refused, wrong, locked out.

| Sound       | Length | Loudness        | What it is like                                                | Keywords                              |
| ----------- | ------ | --------------- | -------------------------------------------------------------- | ------------------------------------- |
| `auth-fail` | 0.51 s | very loud (-13) | A harsh mid buzz with no pitch that grows until it is cut off. | buzzer, denied, error, harsh, wrong   |
| `lockout`   | 0.90 s | loud (-16)      | A harsh, bright buzz in two pulses, close to a second.         | buzzer, lockout, denied, harsh, twice |

## The measurements

Length: how long it sounds. Loud: the loudest 300 ms, dBFS. Attack: time to its
peak, and where in the sound the peak is (0 the start, 1 the end). Held: the
share of it within 20 dB of the peak. Hits: separate strikes. Centre: the middle
of its spectrum, at its start and its end (a rise or a fall). Low, high: the
shares under 200 Hz and over 4 kHz. Pitched: the share of it with one clear
pitch. Notes: its steady pitches in order, Hz. Flutter: how much its level
shakes, and how many times a second.

| Sound                 | Length | Loud  | Attack          | Held | Hits | Centre Hz      | Low  | High | Pitched | Notes                   | Flutter       |
| --------------------- | ------ | ----- | --------------- | ---- | ---- | -------------- | ---- | ---- | ------- | ----------------------- | ------------- |
| `ack`                 | 0.82   | -25.4 | 140 ms at 0.17  | 0.59 | 1    | 386 to 303     | 0.00 | 0.00 | 1.00    | 891 305                 | little        |
| `advisory`            | 0.83   | -15.5 | 80 ms at 0.10   | 0.61 | 1    | 402 to 408     | 0.00 | 0.00 | 1.00    | 516 258 516 258 516 258 | little        |
| `alarm`               | 0.98   | -16.6 | 535 ms at 0.54  | 0.55 | 1    | 110 to 167     | 0.87 | 0.00 | 0.93    | 305 70                  | little        |
| `auth-fail`           | 0.51   | -12.8 | 420 ms at 0.82  | 0.94 | 0    | 1297 to 1310   | 0.00 | 0.01 | 0.00    | none                    | little        |
| `auth-ok`             | 0.69   | -16.2 | 145 ms at 0.21  | 0.70 | 0    | 959 to 1832    | 0.00 | 0.02 | 0.94    | 633 938 1664            | little        |
| `bar-carry`           | 2.06   | -9.4  | 960 ms at 0.46  | 0.55 | 1    | 65 to 79       | 0.99 | 0.00 | 0.36    | 188 94 188              | little        |
| `bar-in`              | 0.41   | -33.7 | 115 ms at 0.28  | 0.71 | 1    | 8010 to 2188   | 0.01 | 0.63 | 0.65    | 1266                    | little        |
| `bar-out`             | 0.46   | -37.6 | 315 ms at 0.69  | 0.62 | 1    | 6458 to 8402   | 0.00 | 0.59 | 0.03    | none                    | 0.20 at 9 Hz  |
| `bar-swing`           | 0.54   | -21.7 | 155 ms at 0.29  | 0.75 | 1    | 173 to 214     | 0.59 | 0.00 | 0.98    | 117                     | little        |
| `battery-critical`    | 0.90   | -20.3 | 285 ms at 0.32  | 0.66 | 1    | 1888 to 1901   | 0.01 | 0.11 | 0.85    | 727 609 1242            | little        |
| `battery-low`         | 1.00   | -17.9 | 305 ms at 0.30  | 0.49 | 1    | 653 to 337     | 0.26 | 0.02 | 0.63    | 211 305 352 211         | little        |
| `bay-in`              | 0.73   | -35.9 | 220 ms at 0.30  | 0.82 | 1    | 13018 to 15404 | 0.01 | 0.93 | 0.06    | none                    | little        |
| `bay-out`             | 0.56   | -37.2 | 160 ms at 0.29  | 0.97 | 1    | 12809 to 15888 | 0.01 | 0.88 | 0.00    | none                    | little        |
| `bell`                | 1.05   | -29.3 | 280 ms at 0.27  | 0.71 | 1    | 209 to 391     | 0.51 | 0.00 | 1.00    | 188 141 305 422         | little        |
| `board-wake`          | 1.07   | -18.8 | 670 ms at 0.63  | 0.81 | 1    | 88 to 65       | 0.99 | 0.00 | 0.85    | 70                      | little        |
| `calculator-in`       | 0.28   | -47.3 | 205 ms at 0.72  | 0.95 | 0    | 4883 to 3552   | 0.14 | 0.32 | 0.04    | none                    | little        |
| `calculator-out`      | 0.32   | -42.9 | 5 ms at 0.02    | 0.86 | 0    | 4779 to 5825   | 0.18 | 0.35 | 0.00    | none                    | little        |
| `charger-in`          | 2.54   | -23.3 | 75 ms at 0.03   | 0.58 | 2    | 4732 to 601    | 0.78 | 0.14 | 0.89    | 141                     | little        |
| `charger-out`         | 1.47   | -32.0 | 170 ms at 0.12  | 0.14 | 1    | 5655 to 12404  | 0.03 | 0.67 | 0.02    | none                    | little        |
| `chrono-in`           | 0.28   | -47.3 | 205 ms at 0.72  | 0.95 | 0    | 4883 to 3552   | 0.14 | 0.32 | 0.04    | none                    | little        |
| `chrono-out`          | 0.32   | -42.9 | 5 ms at 0.02    | 0.86 | 0    | 4779 to 5825   | 0.18 | 0.35 | 0.00    | none                    | little        |
| `controls-in`         | 1.07   | -35.4 | 115 ms at 0.11  | 0.51 | 1    | 12053 to 682   | 0.00 | 0.68 | 0.66    | 375 352 375             | little        |
| `controls-out`        | 0.69   | -31.8 | 105 ms at 0.15  | 0.68 | 0    | 12950 to 7561  | 0.00 | 0.90 | 0.11    | 938                     | little        |
| `copy`                | 0.48   | -18.9 | 85 ms at 0.18   | 0.72 | 1    | 78 to 101      | 1.00 | 0.00 | 0.93    | 70 94                   | 0.56 at 33 Hz |
| `dismiss`             | 0.44   | -32.5 | 65 ms at 0.15   | 0.70 | 1    | 10926 to 15916 | 0.02 | 0.97 | 0.05    | none                    | little        |
| `door-close`          | 1.15   | -15.5 | 660 ms at 0.58  | 0.82 | 3    | 3501 to 603    | 0.29 | 0.13 | 0.23    | 70                      | 0.47 at 14 Hz |
| `door-open`           | 1.15   | -19.6 | 340 ms at 0.30  | 0.89 | 2    | 1367 to 1443   | 0.08 | 0.09 | 0.25    | 703                     | 0.36 at 18 Hz |
| `door-slam`           | 0.64   | -14.5 | 115 ms at 0.18  | 0.74 | 1    | 520 to 121     | 0.76 | 0.02 | 0.13    | none                    | little        |
| `drawer-in`           | 0.53   | -20.0 | 150 ms at 0.28  | 0.70 | 1    | 103 to 55      | 1.00 | 0.00 | 0.63    | 117                     | 0.38 at 36 Hz |
| `drop`                | 0.41   | -36.4 | 15 ms at 0.04   | 0.94 | 0    | 1660 to 2500   | 0.08 | 0.19 | 0.54    | 422                     | little        |
| `flap`                | 0.43   | -30.9 | 155 ms at 0.36  | 0.31 | 3    | 5939 to 4661   | 0.00 | 0.63 | 0.00    | none                    | 1.63 at 14 Hz |
| `frame-in`            | 0.75   | -21.0 | 240 ms at 0.32  | 0.79 | 1    | 104 to 107     | 1.00 | 0.00 | 1.00    | 117                     | 0.24 at 38 Hz |
| `frame-out`           | 0.58   | -28.0 | 495 ms at 0.85  | 0.57 | 1    | 210 to 135     | 0.92 | 0.00 | 1.00    | 141 211 141 117 141     | little        |
| `freeze`              | 0.66   | -24.4 | 340 ms at 0.52  | 0.99 | 0    | 82 to 92       | 0.97 | 0.00 | 0.00    | none                    | little        |
| `glitch`              | 0.39   | -37.3 | 300 ms at 0.78  | 0.99 | 0    | 15770 to 12676 | 0.01 | 0.90 | 0.34    | 16008                   | little        |
| `hold-charge`         | 1.43   | -22.1 | 1425 ms at 1.00 | 0.69 | 0    | 554 to 480     | 0.44 | 0.02 | 0.13    | none                    | little        |
| `hold-drain`          | 1.22   | -17.4 | 365 ms at 0.30  | 0.62 | 2    | 103 to 62      | 0.99 | 0.00 | 0.77    | 117 94 70               | little        |
| `hold-fire`           | 0.47   | -20.9 | 105 ms at 0.22  | 0.41 | 0    | 2548 to 214    | 0.23 | 0.25 | 0.32    | none                    | 0.23 at 15 Hz |
| `key-down`            | 0.35   | -43.5 | 0 ms at 0.00    | 0.61 | 0    | 12513 to 15677 | 0.09 | 0.88 | 0.00    | none                    | little        |
| `key-up`              | 0.47   | -44.7 | 30 ms at 0.06   | 0.53 | 0    | 16008 to 15003 | 0.02 | 0.94 | 0.09    | none                    | little        |
| `lamp-test`           | 3.19   | -39.2 | 3045 ms at 0.96 | 1.00 | 0    | 979 to 1005    | 0.53 | 0.06 | 0.89    | 117                     | little        |
| `lap`                 | 0.40   | -32.4 | 45 ms at 0.11   | 0.68 | 1    | 15656 to 16642 | 0.00 | 0.98 | 0.00    | none                    | little        |
| `launcher-in`         | 0.43   | -47.2 | 50 ms at 0.12   | 0.78 | 1    | 2296 to 2443   | 0.01 | 0.08 | 0.26    | 2320                    | little        |
| `launcher-out`        | 0.47   | -47.2 | 40 ms at 0.08   | 0.75 | 1    | 3190 to 2530   | 0.01 | 0.23 | 0.02    | none                    | little        |
| `lever-off`           | 0.17   | -25.7 | 20 ms at 0.12   | 0.23 | 1    | 4902 to 656    | 0.08 | 0.51 | 0.30    | none                    | little        |
| `lever-on`            | 0.12   | -27.2 | 15 ms at 0.12   | 0.19 | 1    | 4561 to 1428   | 0.03 | 0.41 | 0.00    | none                    | little        |
| `lift`                | 0.45   | -38.5 | 35 ms at 0.08   | 0.87 | 1    | 1228 to 889    | 0.06 | 0.08 | 0.29    | none                    | 0.24 at 11 Hz |
| `lockout`             | 0.90   | -16.4 | 560 ms at 0.62  | 0.88 | 2    | 3123 to 3089   | 0.00 | 0.27 | 0.00    | none                    | little        |
| `map-in`              | 0.61   | -17.3 | 200 ms at 0.33  | 0.81 | 1    | 71 to 67       | 0.99 | 0.00 | 0.96    | 70                      | little        |
| `map-out`             | 0.61   | -14.6 | 145 ms at 0.24  | 0.78 | 1    | 63 to 67       | 1.00 | 0.00 | 1.00    | 70                      | little        |
| `notify`              | 0.79   | -30.2 | 15 ms at 0.02   | 0.51 | 1    | 771 to 680     | 0.00 | 0.00 | 1.00    | 773 656                 | little        |
| `open-folder`         | 1.02   | -24.1 | 360 ms at 0.35  | 0.72 | 1    | 1247 to 62     | 0.97 | 0.01 | 0.02    | none                    | little        |
| `osd-in`              | 0.40   | -42.4 | 170 ms at 0.42  | 0.83 | 1    | 10434 to 15605 | 0.01 | 0.98 | 0.11    | none                    | little        |
| `osd-out`             | 0.38   | -41.4 | 130 ms at 0.35  | 0.79 | 1    | 10817 to 15375 | 0.00 | 0.99 | 0.00    | none                    | little        |
| `osk-drag`            | 2.02   | -19.0 | 1110 ms at 0.55 | 0.67 | 0    | 108 to 75      | 0.99 | 0.00 | 0.02    | 70                      | little        |
| `panel-in`            | 0.29   | -39.1 | 205 ms at 0.71  | 0.86 | 1    | 3981 to 1226   | 0.13 | 0.11 | 0.14    | none                    | 0.25 at 10 Hz |
| `panel-out`           | 0.24   | -37.6 | 175 ms at 0.71  | 0.86 | 1    | 3899 to 219    | 0.86 | 0.04 | 0.29    | none                    | 0.29 at 8 Hz  |
| `passkey`             | 0.10   | -42.4 | 10 ms at 0.10   | 0.68 | 0    | 3952 to 1775   | 0.01 | 0.38 | 0.00    | none                    | little        |
| `peaking-boost`       | 2.06   | -28.9 | 90 ms at 0.04   | 0.13 | 9    | 11734 to 9556  | 0.01 | 0.93 | 0.00    | none                    | 0.21 at 21 Hz |
| `popout-move`         | 1.02   | -24.1 | 360 ms at 0.35  | 0.72 | 1    | 1247 to 62     | 0.97 | 0.01 | 0.02    | none                    | little        |
| `popout-swap`         | 0.41   | -33.2 | 115 ms at 0.28  | 0.70 | 1    | 4372 to 2520   | 0.13 | 0.22 | 0.05    | none                    | little        |
| `power-balanced`      | 0.77   | -28.3 | 595 ms at 0.77  | 0.68 | 2    | 15283 to 4780  | 0.00 | 0.51 | 0.21    | 3961                    | little        |
| `power-on`            | 0.72   | -22.3 | 120 ms at 0.17  | 0.71 | 1    | 217 to 298     | 0.47 | 0.00 | 0.98    | 141 305 141 211 422 211 | little        |
| `power-saver`         | 2.85   | -11.8 | 110 ms at 0.04  | 0.86 | 1    | 90 to 22       | 1.00 | 0.00 | 0.48    | 94 70                   | little        |
| `rack-grid`           | 0.32   | -42.9 | 5 ms at 0.02    | 0.86 | 0    | 4779 to 5825   | 0.18 | 0.35 | 0.00    | none                    | little        |
| `rack-list`           | 0.28   | -47.3 | 205 ms at 0.72  | 0.95 | 0    | 4883 to 3552   | 0.14 | 0.32 | 0.04    | none                    | little        |
| `rad-alert`           | 0.77   | -12.9 | 70 ms at 0.09   | 0.66 | 1    | 1409 to 1194   | 0.00 | 0.00 | 1.00    | 633 2484 609            | little        |
| `reset`               | 1.02   | -25.6 | 380 ms at 0.37  | 0.69 | 1    | 275 to 504     | 0.18 | 0.00 | 1.00    | 141 398 516             | little        |
| `rod-in`              | 1.39   | -17.3 | 545 ms at 0.39  | 0.75 | 0    | 75 to 34       | 0.98 | 0.00 | 0.05    | 70                      | little        |
| `rod-scram`           | 0.88   | -19.3 | 545 ms at 0.62  | 1.00 | 0    | 1332 to 122    | 0.28 | 0.03 | 0.21    | 70                      | little        |
| `scram`               | 1.38   | -12.6 | 150 ms at 0.11  | 0.77 | 2    | 104 to 18      | 0.94 | 0.00 | 0.21    | 164 117 94 70           | little        |
| `scram-guard-close`   | 0.12   | -37.8 | 75 ms at 0.60   | 0.19 | 1    | 8024 to 9443   | 0.00 | 0.95 | 0.00    | none                    | little        |
| `scram-guard-open`    | 0.27   | -33.8 | 230 ms at 0.87  | 0.17 | 2    | 5492 to 9317   | 0.00 | 0.95 | 0.14    | none                    | 1.68 at 11 Hz |
| `servo`               | 0.47   | -24.9 | 25 ms at 0.05   | 0.90 | 1    | 2936 to 1717   | 0.01 | 0.33 | 0.59    | 539 586 539             | little        |
| `settings-panels-in`  | 0.43   | -47.2 | 50 ms at 0.12   | 0.78 | 1    | 2296 to 2443   | 0.01 | 0.08 | 0.26    | 2320                    | little        |
| `settings-panels-out` | 0.47   | -47.2 | 40 ms at 0.08   | 0.75 | 1    | 3190 to 2530   | 0.01 | 0.23 | 0.02    | none                    | little        |
| `shutter`             | 0.31   | -39.9 | 30 ms at 0.10   | 0.37 | 1    | 5513 to 4917   | 0.00 | 0.56 | 0.00    | none                    | 0.52 at 19 Hz |
| `tab`                 | 0.08   | -37.5 | 0 ms at 0.00    | 0.41 | 1    | 4520 to 4186   | 0.00 | 0.26 | 0.12    | none                    | little        |
| `tape-play`           | 0.43   | -22.2 | 5 ms at 0.01    | 0.86 | 1    | 1896 to 693    | 0.55 | 0.15 | 0.23    | 70                      | 0.23 at 32 Hz |
| `tape-seek`           | 0.28   | -26.8 | 115 ms at 0.40  | 0.95 | 0    | 2719 to 2818   | 0.02 | 0.11 | 0.00    | none                    | little        |
| `tape-stop`           | 0.32   | -30.2 | 170 ms at 0.54  | 0.56 | 3    | 2953 to 2794   | 0.00 | 0.19 | 0.00    | none                    | 1.62 at 16 Hz |
| `tick`                | 0.07   | -50.2 | 5 ms at 0.08    | 0.57 | 0    | 9253 to 8764   | 0.04 | 0.89 | 0.00    | none                    | little        |
| `tick2`               | 0.46   | -24.1 | 125 ms at 0.27  | 0.68 | 1    | 295 to 264     | 0.00 | 0.00 | 1.00    | 305 258 234             | 0.38 at 30 Hz |
| `timer`               | 0.47   | -20.1 | 450 ms at 0.95  | 0.44 | 3    | 5363 to 4435   | 0.00 | 0.38 | 0.52    | 3164                    | 3.20 at 10 Hz |
| `toast-error`         | 0.87   | -20.7 | 65 ms at 0.07   | 0.62 | 1    | 131 to 265     | 0.83 | 0.00 | 0.97    | 94 70 469               | little        |
| `toast-info`          | 1.15   | -13.1 | 210 ms at 0.18  | 0.42 | 2    | 97 to 89       | 0.94 | 0.00 | 0.49    | 70 117                  | little        |
| `toast-ok`            | 0.57   | -19.9 | 20 ms at 0.04   | 0.28 | 0    | 715 to 644     | 0.00 | 0.01 | 1.00    | 773 516 797             | little        |
| `toast-warn`          | 1.15   | -11.3 | 440 ms at 0.38  | 0.62 | 1    | 66 to 107      | 0.97 | 0.00 | 0.78    | 70 117                  | 0.21 at 33 Hz |
| `tray-in`             | 0.33   | -28.3 | 155 ms at 0.48  | 0.30 | 1    | 1144 to 580    | 0.07 | 0.03 | 0.56    | 422                     | 0.62 at 9 Hz  |
| `tray-out`            | 0.20   | -26.8 | 145 ms at 0.74  | 0.23 | 1    | 8999 to 9416   | 0.00 | 0.99 | 0.00    | none                    | little        |
| `usb-in`              | 1.23   | -13.9 | 425 ms at 0.35  | 0.76 | 1    | 122 to 124     | 0.93 | 0.00 | 0.50    | 117 141                 | little        |
| `usb-out`             | 1.11   | -11.9 | 365 ms at 0.33  | 0.78 | 1    | 112 to 147     | 0.95 | 0.00 | 0.87    | 117 70 164              | little        |
| `wallpaper-set`       | 0.80   | -37.5 | 615 ms at 0.77  | 0.94 | 1    | 550 to 2704    | 0.17 | 0.12 | 0.23    | 750 70                  | little        |

## Keeping this true

A sound added or replaced: run `measure-sounds.py` (its first lines say how),
put its row in the measurements, and write its line in its family from the
numbers, or from the user's own words where they have described it. A sound
taken out: take its lines out.
