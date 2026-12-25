<!-- assets/sounds/animations-suggested-sounds.md -->
# Suggested sound names for the silent animations

```cpp
#include <iostream>

int main() {
    std::cout << "i wonder if this works" << endl;
    return 0;
}
```

A suggested name for each of the 121 animations that [animations.md](animations.md) lists with "none" as their sound file: 57 new names, and 4 the shell already has. Animations that are the same motion share a name.

- **Naming:** as for the existing sounds, lower case with hyphens; `-out` is something coming out of the frame, `-in` is it going back.
- **Two names in a row:** one for each direction, in the order the row describes the motion.
- **Not wired up:** a new file in `criticality/` is not heard until the shell's code plays that name.
- **Muting:** `sounds.muted` matches the start of a name, so muting `bar` silences every `bar-` sound, and muting `glitch` also silences `glitch-lock`.

## The names

### Record these first

Single, clear events that would gain from a sound.

| File | Rows | What it could sound like |
|---|---|---|
| `bar-out.wav` | 1 | bar sliding out of the frame: short, light steel glide |
| `bar-in.wav` | 1 | the same glide going back, ending in a soft latch |
| `bar-dock.wav` | 1 | carried bar seating in its new place: solid clunk |
| `bar-swing.wav` | 1 | carried bar turning 90 degrees: quick servo twist |
| `frame-in.wav` | 1 | whole frame folding away for a fullscreen window: long, low retract |
| `frame-out.wav` | 1 | frame coming back: the same, reversed |
| `specials-out.wav` | 1 | special-workspace drawer: small tray slide |
| `rail-spark.wav` | 1 | workspace switch on the wide bar: thin electric zip |
| `rail-jump.wav` | 1 | workspace switch on the narrow bar: quick relay hop |
| `flag-out.wav` | 2 | alarm flag popping out of the frame: small spring click |
| `flag-in.wav` | 2 | flag withdrawing: the same, softer |
| `flap-in.wav` | 1 | special workspace sign going: split-flap clack, falling |
| `board-wake.wav` | 1 | lock board returning after sleep: tube warming up |
| `hold-drain.wav` | 4 | hold button let go early: charge bleeding away |
| `scram-release.wav` | 1 | mushroom button springing back: heavy spring thunk |
| `wallpaper-set.wav` | 1 | new wallpaper arriving: soft projector change |
| `map-out.wav` | 1 | fuel map reopened while closing: quick zoom swell |
| `glitch-lock.wav` | 3 | plate locking on: one tiny static tick |
| `popout-move.wav` | 2 | popout travelling to another bar item: short slide |
| `popout-swap.wav` | 1 | popout changing panel: brief channel-change blip |
| `card-snap.wav` | 2 | swiped card springing back: light elastic click |

### Already have a file

Reuse the existing sound; only the shell's code needs changing.

| File | Rows | What it could sound like |
|---|---|---|
| `tray-in.wav` | 1 | update panel's tray closing |
| `key-down.wav` | 1 | tool key pressed |
| `key-up.wav` | 1 | tool key released |
| `dismiss.wav` | 1 | popout notification line sliding off |

### Continuous motion

These last as long as the motion does, so each needs a loop, or a sound that is cut off when the motion ends. Most are better left silent.

| File | Rows | What it could sound like |
|---|---|---|
| `coast.wav` | 49 | scroll running on after a swipe: faint bearing whir |
| `core-coolant.wav` | 1 | wallpaper coolant flow: low liquid hum |
| `core-spin.wav` | 2 | core rings turning: slow rotor hum |
| `battery-sweep.wav` | 1 | charge running up the rod: soft rising hum |
| `bar-carry.wav` | 1 | bar in hand: faint magnetic hover |
| `map-zoom.wav` | 1 | fuel map following the fingers: pitch follows height |
| `paper-move.wav` | 1 | graph paper dragged: paper on a drum |
| `launcher-drag.wav` | 1 | launcher pulled by hand: slow rail ratchet |
| `card-swipe.wav` | 2 | card under the fingers: light friction |
| `osk-drag.wav` | 2 | keyboard being moved: light plate slide |
| `toast-countdown.wav` | 1 | toast's time running down: tiny clockwork |
| `meter-peak.wav` | 1 | audio peak bar: needle flutter |

### Probably best left silent

Tiny, very frequent, or part of a bigger motion that can carry the sound. Named so that the list is complete.

| File | Rows | What it could sound like |
|---|---|---|
| `needle-sweep.wav` | 3 | gauge needle moving: small meter swing |
| `vane-turn.wav` | 1 | wind vane turning: slight metal creak |
| `title-resize.wav` | 1 | window title changing length: short tick-slide |
| `workspace-resize.wav` | 1 | workspace plate changing length: short ratchet |
| `lamp-fit.wav` | 2 | status lamp added or removed: bulb seating |
| `popout-resize.wav` | 2 | popout changing size: short plate shift |
| `stack-settle.wav` | 3 | cards closing up: light stacked taps |
| `stack-shift.wav` | 1 | toasts making room for a drawer: short slide |
| `rail-settle.wav` | 1 | trailing end of the workspace rail catching up |
| `rail-lock.wav` | 1 | rail arriving: one contact tick |
| `drive-knock.wav` | 2 | drawer's recoil at its stop: dull knock |
| `drop-rebound.wav` | 1 | dashboard bouncing off its stop: two soft thuds |
| `glitch-burst.wav` | 1 | static while a plate moves |
| `tube-strike.wav` | 2 | display lighting up: tube strike and buzz |
| `page-glide.wav` | 1 | dashboard page settling: soft slide |
| `bar-strips-out.wav` | 1 | landing strips lighting up: faint hum on |
| `bar-strips-in.wav` | 1 | landing strips going out: faint hum off |
| `tag-out.wav` | 1 | slot label on hover: tiny plate slide |
| `tag-in.wav` | 1 | slot label going back |
| `wallpaper-preview.wav` | 1 | trial colour over the wallpaper: soft lens click |
| `thumb-load.wav` | 1 | wallpaper thumbnail loaded: faint slide-projector tick |
| `legend-dim.wav` | 1 | screenshot legend getting out of the way: soft fade |
| `motion.wav` | 1 | the default motion used inside other parts |
| `actuate.wav` | 1 | drawer stroke that no module uses |

## Every silent animation

Same order, wording and `where` (file:line in the shell repo) as animations.md.

### annunciator

| Animation | When | ms | Suggested sound | Where |
|---|---|---|---|---|
| Coast on alarm history reader | touchpad scroll / coast after lift | 1000 | `coast.wav` | `modules/annunciator/AlarmHistory.qml:1092` |
| Coast on alarm history list | touchpad scroll / coast after lift | 1000 | `coast.wav` | `modules/annunciator/AlarmHistory.qml:791` |

### apps

| Animation | When | ms | Suggested sound | Where |
|---|---|---|---|---|
| Coast on rack keys scroller | touchpad scroll / coast after lift | 1000 | `coast.wav` | `modules/apps/RackKeys.qml:104` |

### assistant

| Animation | When | ms | Suggested sound | Where |
|---|---|---|---|---|
| Coast on assistant conversation view | touchpad scroll / coast after lift | 1000 | `coast.wav` | `modules/assistant/AssistantPane.qml:1375` |
| Coast on assistant sheet view | touchpad scroll / coast after lift | 1000 | `coast.wav` | `modules/assistant/AssistantPane.qml:696` |

### background

| Animation | When | ms | Suggested sound | Where |
|---|---|---|---|---|
| Live-core wallpaper coolant streaks rising up the lattice gaps (continuous y motion) | continuous on the Pulse ambient tick while running/visible (Core.qml:70) | follows | `core-coolant.wav` | `modules/background/Core.qml:187` |
| New wallpaper plate (image or flat colour) fading in over the old one | wallpaper changes and the new image/colour is ready (Plate.onReady -> fade.start | 450 | `wallpaper-set.wav` | `modules/background/Wallpaper.qml:111` |
| Wallpaper trial colour overlay (launcher colour chooser preview) fading in/out | preview colour set / cleared (Wallpapers.preview) | 200 | `wallpaper-preview.wav` | `modules/background/Wallpaper.qml:138` |

### bar

| Animation | When | ms | Suggested sound | Where |
|---|---|---|---|---|
| Active window legend length (height) easing | window title length / compact changes | 260 | `title-resize.wav` | `modules/bar/ActiveWindow.qml:303` |
| Battery rod charge sweep running up the rod | charging (loops on the Pulse tick) | 1800 | `battery-sweep.wav` | `modules/bar/BatteryRod.qml:34` |
| Bar core logo dial and band turning (CoreView) | continuous while animateCore and Pulse running | follows | `core-spin.wav` | `modules/bar/CoreLogo.qml:74` |
| SCRAM button released (scale 0.92 -> 1) | release | 140 | `scram-release.wav` | `modules/bar/Scram.qml:136` |
| SCRAM hold disc draining back | released early / cancelled | 260 | `hold-drain.wav` | `modules/bar/Scram.qml:233` |
| Status lamps plate growing/shrinking in length (implicitHeight on a vertical bar) | lamps fitted/removed | 140 | `lamp-fit.wav` | `modules/bar/StatusLamps.qml:142` |
| Status lamps plate growing/shrinking in length (implicitWidth on a horizontal bar) | lamps fitted/removed | 140 | `lamp-fit.wav` | `modules/bar/StatusLamps.qml:146` |
| Workspaces special-cells drawer sliding out of the workspace plate (drawer 0 -> 1) | opens (drawerWanted true: specials appear / special workspace shown) | 460 | `specials-out.wav` | `modules/bar/Workspaces.qml:153` |
| Workspaces plate length easing when the cell count changes (baseHeight) | workspace added/removed | 260 | `workspace-resize.wav` | `modules/bar/Workspaces.qml:165` |
| Workspace rail lock-on stutter on arrival (flicker 0.2/1/0.45/1) | rail stops moving or spark lands | 110 | `rail-lock.wav` | `modules/bar/Workspaces.qml:241` |
| Workspace indicator rail leading end jumping to the active cell (railTop/railBottom, drawn on a 5px grid, drops out on the way) | workspace switch (narrow bar) | 380 | `rail-jump.wav` | `modules/bar/Workspaces.qml:321` |
| Workspace indicator rail trailing end (bottomAnim) | workspace switch (narrow bar) | 608 | `rail-settle.wav` | `modules/bar/Workspaces.qml:327` |
| Workspace switch spark: the rail run like current along the hex edges, head then tail drawing in (wide bar) | workspace switch on a wide bar | 456 | `rail-spark.wav` | `modules/bar/Workspaces.qml:550` |

### bay

| Animation | When | ms | Suggested sound | Where |
|---|---|---|---|---|
| Service bay alarm flag poking out of the frame (poke width 0 -> 1) | a tool's flag goes up / down (flagAt changes) | 140 | `flag-out.wav`, `flag-in.wav` | `modules/bay/ServiceBay.qml:578` |
| Service bay attention flag poking out of the frame / withdrawing | a tool's condition (alarm/wait/new) raises or drops its flag while the rail is i | 140 | `flag-out.wav`, `flag-in.wav` | `modules/bay/ServiceBay.qml:578` |

### cheatsheet

| Animation | When | ms | Suggested sound | Where |
|---|---|---|---|---|
| Cheatsheet body scroll coast | touchpad scroll / fingers lift | follows | `coast.wav` | `modules/cheatsheet/Cheatsheet.qml:438` |

### chrono

| Animation | When | ms | Suggested sound | Where |
|---|---|---|---|---|
| Chronometer laps list scroll coast | touchpad scroll / fingers lift | follows | `coast.wav` | `modules/chrono/Chronometer.qml:614` |

### components

| Animation | When | ms | Suggested sound | Where |
|---|---|---|---|---|
| Actuate: drawer/door stroke primitive (NumberAnimation). Currently not used by any module | none (unused) | 460 | `actuate.wav` | `components/Actuate.qml:7` |
| Anim: the default motion primitive (NumberAnimation) used inside Behaviors across components (CoreView, Dial, Key, KeySwitch, SlotTag) an... | the owner's Behavior / animation | 260 | `motion.wav` | `components/Anim.qml:6` |
| Coast: inertial touchpad scroll; a list's contentX/contentY keeps moving after the fingers lift, decaying exp(-4*dt). Put inside Flickabl... | two-finger scroll ends with velocity over 60 px/s (Config.scroll.coast) | follows | `coast.wav` | `components/Coast.qml:232` |
| CoreView ring spin: dial and band rings rotate continuously (6*rate and -10*rate deg/s, rate 0.3 to 2.0 by activity) while the 40 core fr... | continuous while running and visible (FrameAnimation CoreView.qml:69 when fluid, | follows | `core-spin.wav` | `components/CoreView.qml:42` |
| Dial needle sweep: `shown` follows value, swinging the ArcGauge needle and arc (only while visible). Used by dashboard/PerformancePage, d... | value changes | 700 | `needle-sweep.wav` | `components/Dial.qml:29` |
| Drive knock: Recoil on the drawer's kick Translate along axis, back towards the frame (amount = stroke.amount * outward: stage 2.5px at 6... | reveal reaches knockAt on the way out (check(), Drive.qml:84-90), stage/ram stro | 160 | `drive-knock.wav` | `components/Drive.qml:110` |
| Glide: base NumberAnimation for hand-following moves (the dashboard's pages settling after a swipe, modules/dashboard/Board.qml) | whatever its owner binds it to (Board page change or swipe release) | 280 | `page-glide.wav` | `components/Glide.qml:7` |
| GlitchHit lock-on: one kick x jitter of ±1px, flicker opacity 1-0.15*i, then 1-0.05*i, then 1, with a torn band (popouts/Popouts, shutter... | hit() when the plate arrives | 55 | `glitch-lock.wav` | `components/GlitchHit.qml:112` |
| GlitchHit in-motion glitch: for the first `span` of a move the plate's kick Translate x jitters ±1px, `fade` opacity dips to 1-0.18*inten... | moving becomes true (burst Timer GlitchHit.qml:84, ticker GlitchHit.qml:98) | 170 | `glitch-burst.wav` | `components/GlitchHit.qml:73` |
| HoldButton drain: progress back to 0, the fill bar shrinks (same modules as fill) | released early (release()), or after the hold completes | 260 | `hold-drain.wav` | `components/HoldButton.qml:71` |
| PowerOn: target opacity strike 0 -> 0.85, drop to dip (0.15), pause, hold at 1, like a tube warming up (content appearing). Used by emoji... | started by the owner when content appears | 185 | `tube-strike.wav` | `components/PowerOn.qml:7` |
| Recoil: target's x/y (a Translate) jumps back by -amount, springs past to +0.35*amount, settles at 0. Only used inside Drive (the knock) | restart() by its owner (Drive knock) | 160 | `drive-knock.wav` | `components/Recoil.qml:8` |
| SlotTag reveal: small machined plate grows out of the right frame (width) or down from the top frame (height), clipped, beside a FrameSlo... | pointer hovers the slot (and not suppressed); hover out retracts it | 140 | `tag-out.wav`, `tag-in.wav` | `components/SlotTag.qml:26` |

### controls

| Animation | When | ms | Suggested sound | Where |
|---|---|---|---|---|
| Controls plate body scroll coast | touchpad scroll / fingers lift | follows | `coast.wav` | `modules/controls/Controls.qml:296` |

### dashboard

| Animation | When | ms | Suggested sound | Where |
|---|---|---|---|---|
| Dashboard plate rebound off its bottom stop (rebound px: up 5, down, up 1.1, down) | end of a whole drop (stroke.onFinished, hard drop from <0.5) | 208 | `drop-rebound.wav` | `modules/dashboard/Dashboard.qml:238` |
| Coast on media source list | touchpad scroll / coast after lift | 1000 | `coast.wav` | `modules/dashboard/MediaPage.qml:490` |
| Coast on media playlist list | touchpad scroll / coast after lift | 1000 | `coast.wav` | `modules/dashboard/MediaPage.qml:606` |
| Weather page wind-vane needle rotating to the wind direction | wind direction data changes | 900 | `vane-turn.wav` | `modules/dashboard/WeatherPage.qml:222` |

### displays

| Animation | When | ms | Suggested sound | Where |
|---|---|---|---|---|
| Coast scroll momentum on the right-hand pane Flickable | two-finger touchpad scroll, then coasting after the fingers lift | 1000 | `coast.wav` | `modules/displays/DisplaysPane.qml:519` |

### drawers

| Animation | When | ms | Suggested sound | Where |
|---|---|---|---|---|
| Carried bar ghost running on into its place on release (barSnap 0 -> 1) | bar let go | 360 | `bar-dock.wav` | `modules/drawers/ContentWindow.qml:1195` |
| Bar landing strips on each edge appearing (opacity) | bar lifted / let go | 140 | `bar-strips-out.wav`, `bar-strips-in.wav` | `modules/drawers/ContentWindow.qml:2131` |
| Carried bar ghost swinging round 90 degrees to lie along the new edge | target edge turns from vertical to horizontal or back | 420 | `bar-swing.wav` | `modules/drawers/ContentWindow.qml:2223` |
| Carried bar ghost following the pointer, shrinking away from the edge and growing back as it nears one (x/y/scale bound to pointer) | bar dragged | follows | `bar-carry.wav` | `modules/drawers/ContentWindow.qml:2234` |
| Bar sliding out of / back into the frame (barReveal -> barWidth) | bar opens/closes (hover, popout open, touch, persistent) | 380 | `bar-out.wav`, `bar-in.wav` | `modules/drawers/ContentWindow.qml:328` |
| Whole frame (and bar) folding away / back (frameReveal -> thickness) | fullscreen window entered / left | 600 | `frame-in.wav`, `frame-out.wav` | `modules/drawers/ContentWindow.qml:338` |
| Empty special workspace sign and outline disappearing (opacity 1 -> 0, scale -> 0.96) | hidden (no longer wanted) | 260 | `flap-in.wav` | `modules/drawers/SpecialSign.qml:91` |

### emoji

| Animation | When | ms | Suggested sound | Where |
|---|---|---|---|---|
| Emoji glyph grid scroll coast | touchpad scroll / fingers lift | follows | `coast.wav` | `modules/emoji/EmojiPicker.qml:587` |

### fuelmap

| Animation | When | ms | Suggested sound | Where |
|---|---|---|---|---|
| Fuel map zoom following the fingers' rise (touchpad gesture) | opened and held by a touchpad swipe (FrameAnimation easing toward fingerZoom) | follows | `map-zoom.wav` | `modules/fuelmap/FuelMapWindow.qml:273` |
| Fuel map coming back out when reopened mid-close (zoom from current -> 1) | FuelMap.show() while it is zooming back in (reopen signal) | 300 | `map-out.wav` | `modules/fuelmap/FuelMapWindow.qml:391` |

### grapher

| Animation | When | ms | Suggested sound | Where |
|---|---|---|---|---|
| Coast on grapher shelf list | touchpad scroll / coast after lift | 1000 | `coast.wav` | `modules/grapher/Grapher.qml:558` |
| Coast on grapher list | touchpad scroll / coast after lift | 1000 | `coast.wav` | `modules/grapher/Grapher.qml:627` |
| Grapher paper panned and zoomed (bitmap shifted/scaled until redrawn) | drag, wheel or pinch on the plot | follows | `paper-move.wav` | `modules/grapher/Plot.qml:183` |

### launcher

| Animation | When | ms | Suggested sound | Where |
|---|---|---|---|---|
| Coast scroll momentum on command list | touchpad scroll / coast after lift | 1000 | `coast.wav` | `modules/launcher/CommandDeck.qml:485` |
| Command deck wallpaper thumbnail fading in once loaded | thumbnail image becomes Ready (appears) | 160 | `thumb-load.wav` | `modules/launcher/CommandDeck.qml:555` |
| Coast scroll momentum on command grid | touchpad scroll / coast after lift | 1000 | `coast.wav` | `modules/launcher/CommandDeck.qml:609` |
| Coast on launcher results list (id coast) | touchpad scroll / coast after lift | 1000 | `coast.wav` | `modules/launcher/Launcher.qml:1443` |
| Launcher plate dragged by hand out of the slot (reveal follows pointer) | drag on the slot handle | follows | `launcher-drag.wav` | `modules/launcher/Launcher.qml:259` |

### lock

| Animation | When | ms | Suggested sound | Where |
|---|---|---|---|---|
| Lock board fading back in on the shut doors after waking | wake from sleep (sleeping -> false with shut = 1) | 140 | `board-wake.wav` | `modules/lock/LockSurface.qml:129` |

### netmon

| Animation | When | ms | Suggested sound | Where |
|---|---|---|---|---|
| Coast on netmon view and side flick (also NetMonPane.qml:655 sideFlick) | touchpad scroll / coast after lift | 1000 | `coast.wav` | `modules/netmon/NetMonPane.qml:507` |

### notifications

| Animation | When | ms | Suggested sound | Where |
|---|---|---|---|---|
| Notification card sliding right under a two-finger swipe (travel Translate, fading to 0.4) | horizontal swipe (Behavior disabled while swiping) | follows | `card-swipe.wav` | `modules/notifications/Card.qml:43` |
| Notification card snapping back to x 0 | swipe ends short (settle timer) | 260 | `card-snap.wav` | `modules/notifications/Card.qml:43` |
| Notification log cards closing up (y) | card added/removed | 260 | `stack-settle.wav` | `modules/notifications/Log.qml:256` |
| Coast on notification log list | touchpad scroll / coast after lift | 1000 | `coast.wav` | `modules/notifications/Log.qml:264` |
| Notification popups closing up (y) | popup added/removed | 260 | `stack-settle.wav` | `modules/notifications/Popups.qml:83` |

### osk

| Animation | When | ms | Suggested sound | Where |
|---|---|---|---|---|
| On-screen keyboard board moved by header drag / two-finger touchpad glide | drag or touchpad scroll on the board (moveTo, Keyboard.qml:190) | follows | `osk-drag.wav` | `modules/osk/Keyboard.qml:199` |
| On-screen keyboard dragged by its grip / two fingers | grip DragHandler (also two-finger move at :664, wheel at :209) | follows | `osk-drag.wav` | `modules/osk/Keyboard.qml:396` |

### planner

| Animation | When | ms | Suggested sound | Where |
|---|---|---|---|---|
| Coast on planner list | touchpad scroll / coast after lift | 1000 | `coast.wav` | `modules/planner/PlannerPane.qml:742` |
| Coast on planner subscriptions list | touchpad scroll / coast after lift | 1000 | `coast.wav` | `modules/planner/PlannerPane.qml:833` |

### plantroom

| Animation | When | ms | Suggested sound | Where |
|---|---|---|---|---|
| Coast on plant room generations list | touchpad scroll / coast after lift | 1000 | `coast.wav` | `modules/plantroom/PlantPane.qml:277` |
| Coast on plant room diff list | touchpad scroll / coast after lift | 1000 | `coast.wav` | `modules/plantroom/PlantPane.qml:395` |
| Coast on plant room inputs list | touchpad scroll / coast after lift | 1000 | `coast.wav` | `modules/plantroom/PlantPane.qml:482` |

### popouts

| Animation | When | ms | Suggested sound | Where |
|---|---|---|---|---|
| Coast on alarm panel scroll | touchpad scroll / coast after lift | 1000 | `coast.wav` | `modules/popouts/AlarmPanel.qml:354` |
| Audio panel per-app peak meter bar width | peak level changes | 60 | `meter-peak.wav` | `modules/popouts/AudioPanel.qml:445` |
| Battery panel generator ArcGauge needle sweep (shown) | Generator.watts changes | 900 | `needle-sweep.wav` | `modules/popouts/BatteryPanel.qml:365` |
| Channels list row fill bar draining back | released early / cancelled / after the rod goes in | 260 | `hold-drain.wav` | `modules/popouts/ChannelsList.qml:182` |
| Core monitor Gauge needles/arcs sweep (shown) | gauge value changes | 900 | `needle-sweep.wav` | `modules/popouts/CoreMonitor.qml:441` |
| Notification popout line sliding right with a two-finger swipe (travel) | horizontal swipe (Behavior disabled while swiping) | follows | `card-swipe.wav` | `modules/popouts/NotifPanel.qml:101` |
| Notification popout line snapping back to x 0 / sliding off to its full width when dismissed | swipe ends (settle timer) or passes a third of the width (dismiss) | 260 | `card-snap.wav`, `dismiss.wav` | `modules/popouts/NotifPanel.qml:101` |
| Popout plate lock-on stutter (GlitchHit.hit: 1px kick, flicker 0.94 -> 0.98 -> 1, one tear) | open stroke finishes (glitch.hit()) | 55 | `glitch-lock.wav` | `modules/popouts/Popouts.qml:262` |
| Popout plate width resize | panel content changes size while fully out (reveal > 0.99) | 260 | `popout-resize.wav` | `modules/popouts/Popouts.qml:286` |
| Popout plate height resize | panel content changes size while fully out | 260 | `popout-resize.wav` | `modules/popouts/Popouts.qml:290` |
| Popout plate moves along a vertical bar to the new anchor item (animatedY) | hover/switch to another bar item while out | 260 | `popout-move.wav` | `modules/popouts/Popouts.qml:302` |
| Popout plate moves along a horizontal bar to the new anchor item (animatedX) | hover/switch to another bar item while out | 260 | `popout-move.wav` | `modules/popouts/Popouts.qml:341` |
| Coast on popout scroller | touchpad scroll / coast after lift | 1000 | `coast.wav` | `modules/popouts/Popouts.qml:470` |
| Popout panel content crossfade out/in when switching panels (loader opacity) | switch to another panel while open (swapTimer at Popouts.qml:580) | 140 | `popout-swap.wav` | `modules/popouts/Popouts.qml:533` |
| Panel content inside the popout strikes up like a display (PowerOn, opacity 0 -> 0.85 -> 0.6 -> 1) | a panel loads (open or switch; strike.restart() at Popouts.qml:493) | 185 | `tube-strike.wav` | `modules/popouts/Popouts.qml:561` |
| Update panel terminal tray sliding back in | closes (run ends, session null) | 260 | `tray-in.wav` | `modules/popouts/UpdatePanel.qml:60` |

### processes

| Animation | When | ms | Suggested sound | Where |
|---|---|---|---|---|
| Coast on process view | touchpad scroll / coast after lift | 1000 | `coast.wav` | `modules/processes/ProcessesPane.qml:297` |

### radios

| Animation | When | ms | Suggested sound | Where |
|---|---|---|---|---|
| Coast on bluetooth left pane | touchpad scroll / coast after lift | 1000 | `coast.wav` | `modules/radios/BluetoothPane.qml:298` |
| Coast on bluetooth device list | touchpad scroll / coast after lift | 1000 | `coast.wav` | `modules/radios/BluetoothPane.qml:522` |
| Coast on network device list | touchpad scroll / coast after lift | 1000 | `coast.wav` | `modules/radios/NetworkPane.qml:493` |
| Coast on network profile list | touchpad scroll / coast after lift | 1000 | `coast.wav` | `modules/radios/NetworkPane.qml:603` |
| Coast on network profile editor | touchpad scroll / coast after lift | 1000 | `coast.wav` | `modules/radios/NetworkPane.qml:974` |

### settings

| Animation | When | ms | Suggested sound | Where |
|---|---|---|---|---|
| Settings ALL table scroll coast | touchpad scroll / fingers lift | follows | `coast.wav` | `modules/settings/AllTable.qml:212` |
| Settings list editor rows scroll coast | touchpad scroll / fingers lift | follows | `coast.wav` | `modules/settings/ListEditor.qml:185` |
| Settings map editor table scroll coast | touchpad scroll / fingers lift | follows | `coast.wav` | `modules/settings/MapEditor.qml:186` |
| Settings outline tree scroll coast | touchpad scroll / fingers lift | follows | `coast.wav` | `modules/settings/OutlineTree.qml:219` |
| Scheme editor colour list scroll coast | touchpad scroll / fingers lift | follows | `coast.wav` | `modules/settings/SchemeEditor.qml:409` |
| Scheme editor side list scroll coast | touchpad scroll / fingers lift | follows | `coast.wav` | `modules/settings/SchemeEditor.qml:732` |
| Settings combo box drop-down list scroll coast | touchpad scroll / fingers lift | follows | `coast.wav` | `modules/settings/SetCombo.qml:145` |
| Settings menu rows scroll coast | touchpad scroll / fingers lift | follows | `coast.wav` | `modules/settings/SetMenu.qml:201` |
| Settings section tab bar scroll coast | touchpad scroll / fingers lift (mouse wheel steps tabs instantly via positionVie | follows | `coast.wav` | `modules/settings/SetTabBar.qml:35` |
| Settings main pane scroll coasting after touchpad fingers lift | two-finger scroll / fingers lift (Coast FrameAnimation, components/Coast.qml:232 | follows | `coast.wav` | `modules/settings/SettingsWindow.qml:828` |

### shiftlog

| Animation | When | ms | Suggested sound | Where |
|---|---|---|---|---|
| Shift log scroll coasts (pad, list, rack) | touchpad scroll / fingers lift (also :417, :817) | follows | `coast.wav` | `modules/shiftlog/ShiftLogPane.qml:347` |
| Coast on shift log list | touchpad scroll / coast after lift | 1000 | `coast.wav` | `modules/shiftlog/ShiftLogPane.qml:417` |
| Coast on shift log rack | touchpad scroll / coast after lift | 1000 | `coast.wav` | `modules/shiftlog/ShiftLogPane.qml:817` |
| Shift log SCRAP hold key's fill bar draining back | released early (or after firing) | 260 | `hold-drain.wav` | `modules/shiftlog/ShiftLogPane.qml:936` |

### shutter

| Animation | When | ms | Suggested sound | Where |
|---|---|---|---|---|
| Shutter legend plate fading out of the pointer's way | pointer near the legend or dragging a region (opacity 1 <-> 0.12) | 140 | `legend-dim.wav` | `modules/shutter/Exposure.qml:338` |
| Darkroom preview plate arriving with a glitch lock-on (one tear and a flicker) | preview window opens (Component.onCompleted -> arrive.hit(), Preview.qml:1337) | 55 | `glitch-lock.wav` | `modules/shutter/Preview.qml:1331` |

### switcher

| Animation | When | ms | Suggested sound | Where |
|---|---|---|---|---|
| Window switcher grid scroll coast | touchpad scroll / fingers lift | follows | `coast.wav` | `modules/switcher/Switcher.qml:337` |

### toasts

| Animation | When | ms | Suggested sound | Where |
|---|---|---|---|---|
| Toast countdown rod running down (width by remaining/timeout) | while a timed toast is up | follows | `toast-countdown.wav` | `modules/toasts/ToastStack.qml:158` |
| Remaining toasts closing up (y) | a toast added/removed | 260 | `stack-settle.wav` | `modules/toasts/ToastStack.qml:201` |
| Toast stack sliding sideways to clear a drawer (x) | a drawer crowds the stack / leaves | 260 | `stack-shift.wav` | `modules/toasts/ToastStack.qml:55` |

### tools

| Animation | When | ms | Suggested sound | Where |
|---|---|---|---|---|
| Tool key cap driving down onto its skirt (cap y 0 -> s(3)) and springing back | press/release on a tool key (tkMouse.pressed) | 140 | `key-down.wav`, `key-up.wav` | `modules/tools/Toolbox.qml:960` |

### units

| Animation | When | ms | Suggested sound | Where |
|---|---|---|---|---|
| Coast on units list | touchpad scroll / coast after lift | 1000 | `coast.wav` | `modules/units/UnitsPane.qml:172` |
| Coast on units journal | touchpad scroll / coast after lift | 1000 | `coast.wav` | `modules/units/UnitsPane.qml:433` |
