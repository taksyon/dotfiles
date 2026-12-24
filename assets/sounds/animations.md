<!-- assets/sounds/animations.md -->
# The shell's animations and their sounds

Every animation of criticality-shell's that moves, slides, scales, turns or reveals
something, with the sound played with it and the file that is heard: yours
(`criticality/`, `sounds.directory`) where you have it, else the shell's
bundled one. Durations are at `appearance.animationSpeed` 1. Made from a
read of the shell's code; `where` is file:line in the shell repo.

## Summary

| Area | Animations | Silent |
|---|---|---|
| annunciator | 2 | 2 |
| apps | 4 | 1 |
| assistant | 4 | 2 |
| background | 3 | 3 |
| bar | 17 | 13 |
| bay | 8 | 2 |
| calculator | 6 | 0 |
| cheatsheet | 3 | 1 |
| chrono | 5 | 1 |
| components | 19 | 13 |
| controls | 11 | 1 |
| dashboard | 23 | 4 |
| displays | 2 | 1 |
| drawers | 9 | 7 |
| editor | 4 | 0 |
| emoji | 9 | 1 |
| files | 3 | 0 |
| fuelmap | 13 | 2 |
| grapher | 3 | 3 |
| idle | 4 | 0 |
| launcher | 8 | 5 |
| lock | 12 | 1 |
| mimic | 4 | 0 |
| netmon | 2 | 1 |
| notifications | 11 | 5 |
| osd | 2 | 0 |
| osk | 6 | 2 |
| planner | 2 | 2 |
| plantroom | 3 | 3 |
| polkit | 2 | 0 |
| popouts | 27 | 16 |
| processes | 2 | 1 |
| radios | 5 | 5 |
| services | 4 | 0 |
| settings | 12 | 10 |
| shiftlog | 7 | 4 |
| shutter | 9 | 2 |
| switcher | 3 | 1 |
| toasts | 5 | 3 |
| tools | 3 | 1 |
| units | 3 | 2 |
| **all** | **284** | **121** |

## annunciator

| Animation | When | ms | Sound file | Where |
|---|---|---|---|---|
| Coast on alarm history reader | touchpad scroll / coast after lift | 1000 | none | `modules/annunciator/AlarmHistory.qml:1092` |
| Coast on alarm history list | touchpad scroll / coast after lift | 1000 | none | `modules/annunciator/AlarmHistory.qml:791` |

## apps

| Animation | When | ms | Sound file | Where |
|---|---|---|---|---|
| Apparatus (apps rack) plate sliding out of the top/bottom frame (Drive out, axis y) | opens | 280 | `controls-out.wav` (yours), `panel-out.wav` (yours) | `modules/apps/Apparatus.qml:207` |
| Apparatus plate pulled back into the frame (Drive in) | closes | 210 | `controls-in.wav` (yours), `panel-in.wav` (yours) | `modules/apps/Apparatus.qml:207` |
| Coast on rack keys scroller | touchpad scroll / coast after lift | 1000 | none | `modules/apps/RackKeys.qml:104` |
| Rack key tile cap pressed down (y by skirt) | press / release | 140 | `key-down.wav` (yours), `key-up.wav` (yours) | `modules/apps/RackKeys.qml:173` |

## assistant

| Animation | When | ms | Sound file | Where |
|---|---|---|---|---|
| Coast on assistant conversation view | touchpad scroll / coast after lift | 1000 | none | `modules/assistant/AssistantPane.qml:1375` |
| Coast on assistant sheet view | touchpad scroll / coast after lift | 1000 | none | `modules/assistant/AssistantPane.qml:696` |
| Assistant plate driven out of the right frame (Drive, out) | assistant opens (shortcut, IPC, frame slot) | 280 | `panel-out.wav` (yours) | `modules/assistant/AssistantPlate.qml:179` |
| Assistant plate pulled back into the frame (Drive, in) | assistant closes (Escape, click elsewhere, toggle, pop out to window) | 210 | `panel-in.wav` (yours) | `modules/assistant/AssistantPlate.qml:179` |

## background

| Animation | When | ms | Sound file | Where |
|---|---|---|---|---|
| Live-core wallpaper coolant streaks rising up the lattice gaps (continuous y motion) | continuous on the Pulse ambient tick while running/visible (Core.qml:70) | follows | none | `modules/background/Core.qml:187` |
| New wallpaper plate (image or flat colour) fading in over the old one | wallpaper changes and the new image/colour is ready (Plate.onReady -> fade.start | 450 | none | `modules/background/Wallpaper.qml:111` |
| Wallpaper trial colour overlay (launcher colour chooser preview) fading in/out | preview colour set / cleared (Wallpapers.preview) | 200 | none | `modules/background/Wallpaper.qml:138` |

## bar

| Animation | When | ms | Sound file | Where |
|---|---|---|---|---|
| Active window legend length (height) easing | window title length / compact changes | 260 | none | `modules/bar/ActiveWindow.qml:303` |
| Battery rod charge sweep running up the rod | charging (loops on the Pulse tick) | 1800 | none | `modules/bar/BatteryRod.qml:34` |
| Bar core logo dial and band turning (CoreView) | continuous while animateCore and Pulse running | follows | none | `modules/bar/CoreLogo.qml:74` |
| SCRAM mushroom button pressed in (scale 1 -> 0.92) | press | 140 | `hold-charge.wav` (yours) | `modules/bar/Scram.qml:136` |
| SCRAM button released (scale 0.92 -> 1) | release | 140 | none | `modules/bar/Scram.qml:136` |
| SCRAM hold: disc of light growing from the button's middle (progress) | press and hold with guard up | 1000 | `hold-charge.wav` (yours), `hold-fire.wav` (yours) | `modules/bar/Scram.qml:219` |
| SCRAM hold disc draining back | released early / cancelled | 260 | none | `modules/bar/Scram.qml:233` |
| SCRAM hinged clear guard swinging up (Rotation angle 0 -> 106) | lift() (guard opens) | 420 | `lift.wav` (yours) | `modules/bar/Scram.qml:285` |
| SCRAM guard dropping shut (angle 106 -> 0) | drop() (guard closes, also when its popout goes) | 420 | `drop.wav` (yours) | `modules/bar/Scram.qml:285` |
| Status lamps plate growing/shrinking in length (implicitHeight on a vertical bar) | lamps fitted/removed | 140 | none | `modules/bar/StatusLamps.qml:142` |
| Status lamps plate growing/shrinking in length (implicitWidth on a horizontal bar) | lamps fitted/removed | 140 | none | `modules/bar/StatusLamps.qml:146` |
| Workspaces special-cells drawer sliding out of the workspace plate (drawer 0 -> 1) | opens (drawerWanted true: specials appear / special workspace shown) | 460 | none | `modules/bar/Workspaces.qml:153` |
| Workspaces plate length easing when the cell count changes (baseHeight) | workspace added/removed | 260 | none | `modules/bar/Workspaces.qml:165` |
| Workspace rail lock-on stutter on arrival (flicker 0.2/1/0.45/1) | rail stops moving or spark lands | 110 | none | `modules/bar/Workspaces.qml:241` |
| Workspace indicator rail leading end jumping to the active cell (railTop/railBottom, drawn on a 5px grid, drops out on the way) | workspace switch (narrow bar) | 380 | none | `modules/bar/Workspaces.qml:321` |
| Workspace indicator rail trailing end (bottomAnim) | workspace switch (narrow bar) | 608 | none | `modules/bar/Workspaces.qml:327` |
| Workspace switch spark: the rail run like current along the hex edges, head then tail drawing in (wide bar) | workspace switch on a wide bar | 456 | none | `modules/bar/Workspaces.qml:550` |

## bay

| Animation | When | ms | Sound file | Where |
|---|---|---|---|---|
| Service bay key rail sliding out of the frame (reveal) | opens (shown true) | 140 | `bay-out.wav` (yours), `slide.wav` (bundled) | `modules/bay/ServiceBay.qml:103` |
| Service bay key rail sliding back into the frame | closes (shown false) | 140 | `bay-in.wav` (yours), `slide.wav` (bundled) | `modules/bay/ServiceBay.qml:103` |
| Service bay tool rail sliding out of the right frame | rail shown (hover/click/finger/IPC) | 140 | `bay-out.wav` (yours), `slide.wav` (bundled) | `modules/bay/ServiceBay.qml:103` |
| Service bay tool rail sliding back into the frame | rail hidden | 140 | `bay-in.wav` (yours), `slide.wav` (bundled) | `modules/bay/ServiceBay.qml:103` |
| Service bay key cap pressed down / latched (y) | press / release / latch | 140 | `key-down.wav` (yours), `key-up.wav` (yours) | `modules/bay/ServiceBay.qml:464` |
| Service bay key cap travelling down/up (pressed / latched) | bay key pressed / released / latch changes | 140 | `key-down.wav` (yours), `key-up.wav` (yours) | `modules/bay/ServiceBay.qml:464` |
| Service bay alarm flag poking out of the frame (poke width 0 -> 1) | a tool's flag goes up / down (flagAt changes) | 140 | none | `modules/bay/ServiceBay.qml:578` |
| Service bay attention flag poking out of the frame / withdrawing | a tool's condition (alarm/wait/new) raises or drops its flag while the rail is i | 140 | none | `modules/bay/ServiceBay.qml:578` |

## calculator

| Animation | When | ms | Sound file | Where |
|---|---|---|---|---|
| Calculator plate, out of the right frame (or down from the top frame) (reveal 0->1) | opens (isOpen true) | 280 | `calculator-out.wav` (yours), `panel-out.wav` (yours) | `modules/calculator/Calculator.qml:283` |
| Calculator plate, back into the frame (reveal ->0) | closes (isOpen false) | 210 | `calculator-in.wav` (yours), `panel-in.wav` (yours) | `modules/calculator/Calculator.qml:283` |
| Calculator plate sliding out of the side/top frame | opens (Drive out, stroke osdStroke = slide) | 280 | `calculator-out.wav` (yours), `panel-out.wav` (yours) | `modules/calculator/Calculator.qml:283` |
| Calculator plate pulled back into the frame | closes (Drive in) | 210 | `calculator-in.wav` (yours), `panel-in.wav` (yours) | `modules/calculator/Calculator.qml:283` |
| Calculator function bank folding out/in (bankOut widens the plate and reveals the bank) | f(x) key toggles extended (open/close) | 260 | `key-down.wav` (yours) | `modules/calculator/Calculator.qml:68` |
| Calculator function bank folding out / in (plate widens) | f(x) key toggled (Calculator.qml:440) | 260 | `key-down.wav` (yours), `key-up.wav` (yours) | `modules/calculator/Calculator.qml:68` |

## cheatsheet

| Animation | When | ms | Sound file | Where |
|---|---|---|---|---|
| Cheatsheet card rising 24px into place and fading in, with the room dimming behind it (card.shown 0->1) | opens (Component.onCompleted; window is destroyed on close with no out-animation | 260 | `panel-out.wav` (yours), `panel-in.wav` (yours) | `modules/cheatsheet/Cheatsheet.qml:185` |
| Key-controls cheatsheet card rising 24 px into place and fading in, room dim fading with it | cheatsheet opens (card created, shown = 1) | 260 | `panel-out.wav` (yours) | `modules/cheatsheet/Cheatsheet.qml:185` |
| Cheatsheet body scroll coast | touchpad scroll / fingers lift | follows | none | `modules/cheatsheet/Cheatsheet.qml:438` |

## chrono

| Animation | When | ms | Sound file | Where |
|---|---|---|---|---|
| Chronometer plate, out of the right frame (or down from the top frame) (reveal 0->1) | opens (isOpen true) | 280 | `chrono-out.wav` (yours), `panel-out.wav` (yours) | `modules/chrono/Chronometer.qml:170` |
| Chronometer plate, back into the frame (reveal ->0) | closes (isOpen false) | 210 | `chrono-in.wav` (yours), `panel-in.wav` (yours) | `modules/chrono/Chronometer.qml:170` |
| Chronometer (timer/stopwatch) plate sliding out of the frame | opens (Drive out, osdStroke = slide) | 280 | `chrono-out.wav` (yours), `panel-out.wav` (yours) | `modules/chrono/Chronometer.qml:170` |
| Chronometer plate pulled back into the frame | closes (Drive in) | 210 | `chrono-in.wav` (yours), `panel-in.wav` (yours) | `modules/chrono/Chronometer.qml:170` |
| Chronometer laps list scroll coast | touchpad scroll / fingers lift | follows | none | `modules/chrono/Chronometer.qml:614` |

## components

| Animation | When | ms | Sound file | Where |
|---|---|---|---|---|
| Actuate: drawer/door stroke primitive (NumberAnimation). Currently not used by any module | none (unused) | 460 | none | `components/Actuate.qml:7` |
| Anim: the default motion primitive (NumberAnimation) used inside Behaviors across components (CoreView, Dial, Key, KeySwitch, SlotTag) an... | the owner's Behavior / animation | 260 | none | `components/Anim.qml:6` |
| Coast: inertial touchpad scroll; a list's contentX/contentY keeps moving after the fingers lift, decaying exp(-4*dt). Put inside Flickabl... | two-finger scroll ends with velocity over 60 px/s (Config.scroll.coast) | follows | none | `components/Coast.qml:232` |
| CoreView ring spin: dial and band rings rotate continuously (6*rate and -10*rate deg/s, rate 0.3 to 2.0 by activity) while the 40 core fr... | continuous while running and visible (FrameAnimation CoreView.qml:69 when fluid, | follows | none | `components/CoreView.qml:42` |
| Dial needle sweep: `shown` follows value, swinging the ArcGauge needle and arc (only while visible). Used by dashboard/PerformancePage, d... | value changes | 700 | none | `components/Dial.qml:29` |
| Drive knock: Recoil on the drawer's kick Translate along axis, back towards the frame (amount = stroke.amount * outward: stage 2.5px at 6... | reveal reaches knockAt on the way out (check(), Drive.qml:84-90), stage/ram stro | 160 | none | `components/Drive.qml:110` |
| Drive OUT: target.reveal 0 to 1 (drawer/plate slides out of the frame). Stroke-dependent: slide 280ms curve [0.22,1,0.36,1]; servo 320ms ... | open becomes true (onOpenChanged -> drive(), Drive.qml:42/59-63) | 280 | `drawer-out.wav` (bundled), `slide.wav` (bundled), `servo.wav` (yours), `ram.wav` (bundled) | `components/Drive.qml:92` |
| Drive IN: target.reveal back to 0 (drawer/plate pulled back into the frame), same modules as Drive OUT | open becomes false (drive(), Drive.qml:64-67) | 210 | `drawer-in.wav` (yours) | `components/Drive.qml:92` |
| Glide: base NumberAnimation for hand-following moves (the dashboard's pages settling after a swipe, modules/dashboard/Board.qml) | whatever its owner binds it to (Board page change or swipe release) | 280 | none | `components/Glide.qml:7` |
| GlitchHit lock-on: one kick x jitter of ±1px, flicker opacity 1-0.15*i, then 1-0.05*i, then 1, with a torn band (popouts/Popouts, shutter... | hit() when the plate arrives | 55 | none | `components/GlitchHit.qml:112` |
| GlitchHit in-motion glitch: for the first `span` of a move the plate's kick Translate x jitters ±1px, `fade` opacity dips to 1-0.18*inten... | moving becomes true (burst Timer GlitchHit.qml:84, ticker GlitchHit.qml:98) | 170 | none | `components/GlitchHit.qml:73` |
| HoldButton fill: progress 0 to 1 grows the accent fill bar's width across the button. Used by dashboard/OperatorPage, editor/PromptStrip,... | press and hold (mouse press, or Enter/Space) | 900 | `hold-charge.wav` (yours), `hold-fire.wav` (yours) | `components/HoldButton.qml:57` |
| HoldButton drain: progress back to 0, the fill bar shrinks (same modules as fill) | released early (release()), or after the hold completes | 260 | none | `components/HoldButton.qml:71` |
| Key cap travel: cap y drops onto its skirt (skirt px while pressed, 2/3 of that while a latch key is lit). Used very widely (Panel and ab... | press / release, latch lit change | 140 | `key-down.wav` (yours), `key-up.wav` (yours) | `components/Key.qml:60` |
| KeySwitch pip: indicator bar slides x to the active side. Used by popouts/AudioPanel, popouts/BluetoothPanel, popouts/NetworkPanel | checked toggles (click) | 140 | `lever-off.wav` (yours), `lever-on.wav` (yours) | `components/KeySwitch.qml:38` |
| LeverSwitch lever throw: throwPos -1 to 1 drives a Scale yScale on the bat-handle arm and its shadow (it flips up or down through centre,... | checked toggles (click) | 110 | `lever-off.wav` (yours), `lever-on.wav` (yours) | `components/LeverSwitch.qml:102` |
| PowerOn: target opacity strike 0 -> 0.85, drop to dip (0.15), pause, hold at 1, like a tube warming up (content appearing). Used by emoji... | started by the owner when content appears | 185 | none | `components/PowerOn.qml:7` |
| Recoil: target's x/y (a Translate) jumps back by -amount, springs past to +0.35*amount, settles at 0. Only used inside Drive (the knock) | restart() by its owner (Drive knock) | 160 | none | `components/Recoil.qml:8` |
| SlotTag reveal: small machined plate grows out of the right frame (width) or down from the top frame (height), clipped, beside a FrameSlo... | pointer hovers the slot (and not suppressed); hover out retracts it | 140 | none | `components/SlotTag.qml:26` |

## controls

| Animation | When | ms | Sound file | Where |
|---|---|---|---|---|
| Controls plate body scroll coast | touchpad scroll / fingers lift | follows | none | `modules/controls/Controls.qml:296` |
| Controls KEEP AWAKE drop-down opening/closing (height) | KEEP AWAKE row clicked | 140 | `tab.wav` (yours) | `modules/controls/Controls.qml:621` |
| Controls KEEP AWAKE expand chevron rotating 0 <-> 180 | KEEP AWAKE row clicked | 140 | `tab.wav` (yours) | `modules/controls/Controls.qml:671` |
| Controls KEEP AWAKE chevron rotating 0 <-> 180 | keep-awake header clicked | 140 | `tab.wav` (yours) | `modules/controls/Controls.qml:671` |
| Controls NIGHT LIGHT drop-down opening/closing (height) | NIGHT LIGHT row clicked | 140 | `tab.wav` (yours) | `modules/controls/Controls.qml:735` |
| Controls NIGHT LIGHT expand chevron rotating 0 <-> 180 | NIGHT LIGHT row clicked | 140 | `tab.wav` (yours) | `modules/controls/Controls.qml:786` |
| Controls NIGHT LIGHT chevron rotating 0 <-> 180 | night-light header clicked | 140 | `tab.wav` (yours) | `modules/controls/Controls.qml:786` |
| Control panel plate sliding out of the top/bottom frame (Drive out, axis y) | opens | 280 | `controls-out.wav` (yours), `panel-out.wav` (yours) | `modules/controls/Controls.qml:95` |
| Control panel plate pulled back into the frame (Drive in) | closes | 210 | `controls-in.wav` (yours), `panel-in.wav` (yours) | `modules/controls/Controls.qml:95` |
| Controls plate sliding out of the corner frame (top or bottom) | opens (Drive out, osdStroke = slide) | 280 | `controls-out.wav` (yours), `panel-out.wav` (yours) | `modules/controls/Controls.qml:95` |
| Controls plate pulled back into the frame | closes (Drive in) | 210 | `controls-in.wav` (yours), `panel-in.wav` (yours) | `modules/controls/Controls.qml:95` |

## dashboard

| Animation | When | ms | Sound file | Where |
|---|---|---|---|---|
| Dashboard rotary page-selector knob pointer swinging to the page | switch (tab change) | 280 | `tab.wav` (yours) | `modules/dashboard/Board.qml:130` |
| Dashboard page carriage (accent bar under the page keys) sliding along its rail | switch (tab change) | 280 | `tab.wav` (yours) | `modules/dashboard/Board.qml:268` |
| Dashboard page carriage width resizing to the new key | switch (tab change) | 280 | `tab.wav` (yours) | `modules/dashboard/Board.qml:271` |
| Dashboard page viewport height resizing to the current page | switch (tab change) / page content height change | 280 | `tab.wav` (yours) | `modules/dashboard/Board.qml:336` |
| Dashboard page strip sliding horizontally to the selected page | switch (tab change: key, step(), touchpad swipe) | 280 | `tab.wav` (yours) | `modules/dashboard/Board.qml:345` |
| Dashboard plate, dropping down out of the top frame (reveal 0->1; clip height and drawer y) | opens (isOpen true -> drive(), Dashboard.qml:197) | 340 | `drop.wav` (yours) | `modules/dashboard/Dashboard.qml:220` |
| Dashboard plate, pushed back up into the top frame (reveal ->0) | closes (isOpen false -> drive()) | 320 | `lift.wav` (yours) | `modules/dashboard/Dashboard.qml:220` |
| Dashboard plate rebound off its bottom stop (rebound px: up 5, down, up 1.1, down) | end of a whole drop (stroke.onFinished, hard drop from <0.5) | 208 | none | `modules/dashboard/Dashboard.qml:238` |
| Dashboard plate width resizing (bodyWidth) | page/content size change while fully open (reveal>0.99), e.g. tab switch | 260 | `tab.wav` (yours) | `modules/dashboard/Dashboard.qml:270` |
| Dashboard plate height resizing (bodyHeight) | page/content size change while fully open, e.g. tab switch | 260 | `tab.wav` (yours) | `modules/dashboard/Dashboard.qml:274` |
| Fuel channels tray ejecting out of the dashboard plate's right edge (channelsShown -> width) | opens (channelsOpen true on performance page, plate fully down) | 260 | `tray-out.wav` (yours) | `modules/dashboard/Dashboard.qml:278` |
| Fuel channels tray retracting back into the dashboard plate (channelsShown -> 0) | closes (channelsOpen false, tab leaves page 2, or dashboard closing) | 260 | `tray-in.wav` (yours) | `modules/dashboard/Dashboard.qml:278` |
| Terminal tray ejecting down from under the dashboard plate (trayShown -> height) | opens (termOpen true, plate fully down) | 260 | `tray-out.wav` (yours) | `modules/dashboard/Dashboard.qml:283` |
| Terminal tray retracting back under the dashboard plate (trayShown -> 0) | closes (termOpen false, or dashboard closing) | 260 | `tray-in.wav` (yours) | `modules/dashboard/Dashboard.qml:283` |
| Media page pinch roller dropping clear of / pressing onto the tape (y) | play/pause (Players.playing changes) | 260 | `tape-stop.wav` (yours), `tape-play.wav` (yours) | `modules/dashboard/MediaPage.qml:240` |
| Media page pinch roller spinning (continuous rotation) | while transport turning (playing and page live) | follows | `tape-play.wav` (yours) | `modules/dashboard/MediaPage.qml:243` |
| Media page source selector overlay fading in/out over the reels | SOURCE key toggles selecting (opens/closes); closes on pick | 140 | `tape-seek.wav` (yours), `key-down.wav` (yours) | `modules/dashboard/MediaPage.qml:359` |
| Coast on media source list | touchpad scroll / coast after lift | 1000 | none | `modules/dashboard/MediaPage.qml:490` |
| Media page playlists overlay fading in/out over the reels | playlist key toggles listing (opens/closes); closes on pick | 140 | `tape-seek.wav` (yours), `key-down.wav` (yours) | `modules/dashboard/MediaPage.qml:514` |
| Coast on media playlist list | touchpad scroll / coast after lift | 1000 | none | `modules/dashboard/MediaPage.qml:606` |
| Performance page channels-key chevron rotating 0->180 | channels tray opens/closes | 260 | `tray-out.wav` (yours), `tray-in.wav` (yours) | `modules/dashboard/PerformancePage.qml:355` |
| Media page tape reels spinning (continuous rotation, both reels) | while transport turning (running bound at MediaPage.qml:111/122) | follows | `tape-play.wav` (yours) | `modules/dashboard/TapeReel.qml:24` |
| Weather page wind-vane needle rotating to the wind direction | wind direction data changes | 900 | none | `modules/dashboard/WeatherPage.qml:222` |

## displays

| Animation | When | ms | Sound file | Where |
|---|---|---|---|---|
| Displays layout monitor tile dragged with the pointer (snaps back on release) | press and drag a monitor tile | follows | `tick.wav` (yours), `drop.wav` (yours) | `modules/displays/DisplaysPane.qml:322` |
| Coast scroll momentum on the right-hand pane Flickable | two-finger touchpad scroll, then coasting after the fingers lift | 1000 | none | `modules/displays/DisplaysPane.qml:519` |

## drawers

| Animation | When | ms | Sound file | Where |
|---|---|---|---|---|
| Carried bar ghost running on into its place on release (barSnap 0 -> 1) | bar let go | 360 | none | `modules/drawers/ContentWindow.qml:1195` |
| Bar landing strips on each edge appearing (opacity) | bar lifted / let go | 140 | none | `modules/drawers/ContentWindow.qml:2131` |
| Carried bar ghost swinging round 90 degrees to lie along the new edge | target edge turns from vertical to horizontal or back | 420 | none | `modules/drawers/ContentWindow.qml:2223` |
| Carried bar ghost following the pointer, shrinking away from the edge and growing back as it nears one (x/y/scale bound to pointer) | bar dragged | follows | none | `modules/drawers/ContentWindow.qml:2234` |
| Bar sliding out of / back into the frame (barReveal -> barWidth) | bar opens/closes (hover, popout open, touch, persistent) | 380 | none | `modules/drawers/ContentWindow.qml:328` |
| Whole frame (and bar) folding away / back (frameReveal -> thickness) | fullscreen window entered / left | 600 | none | `modules/drawers/ContentWindow.qml:338` |
| Empty special workspace sign: frame outline fading in | shown (empty special workspace, after 280 ms delay) | 260 | `flap.wav` (yours) | `modules/drawers/SpecialSign.qml:66` |
| Empty special workspace sign and outline disappearing (opacity 1 -> 0, scale -> 0.96) | hidden (no longer wanted) | 260 | none | `modules/drawers/SpecialSign.qml:91` |
| Empty special workspace sign plate appearing (opacity 0 -> 1, scale 0.96 -> 1) | shown | 260 | `flap.wav` (yours) | `modules/drawers/SpecialSign.qml:94` |

## editor

| Animation | When | ms | Sound file | Where |
|---|---|---|---|---|
| Editor bench (the editor body/hitbox) sliding out from behind the assistant plate's free edge; hitbox width = (benchW+rim)*reveal | opens/closes: `out` flips once the assistant plate is fully out with benchOut (a | 260 | `tray-out.wav` (yours), `tray-in.wav` (yours) | `modules/editor/EditorBench.qml:66` |
| Editor header menu bar sliding out to the right of the menu key (menuSlot width 0 -> menuBar width, clipped) | opens/closes: menu key clicked (pane.menuOut toggled); also closes when a menu i | 260 | `key-down.wav` (yours), `key-up.wav` (yours) | `modules/editor/EditorPane.qml:1498` |
| Editor file tree column widening in from the left / collapsing (treeColumn width 0 <-> treeRoom) | opens/closes: toggleTree() (treeShown toggled), or treeShown set true on reveal- | 260 | `tick.wav` (yours) | `modules/editor/EditorPane.qml:1788` |
| Editor fault list panel growing up from the bottom / shrinking (implicitHeight 0 <-> t(190), clipped) | opens/closes: faultsShown toggled (status strip fault count click, Ctrl+Shift+M, | 260 | `tick.wav` (yours) | `modules/editor/FaultList.qml:28` |

## emoji

| Animation | When | ms | Sound file | Where |
|---|---|---|---|---|
| Emoji picker plate, up out of the bottom frame (reveal 0->1) | opens (isOpen true) | 320 | `servo.wav` (yours) | `modules/emoji/EmojiPicker.qml:201` |
| Emoji picker plate, back down into the bottom frame (reveal ->0) | closes (isOpen false) | 210 | `drawer-in.wav` (yours) | `modules/emoji/EmojiPicker.qml:201` |
| Emoji picker plate driven up out of the bottom frame | opens (Drive out, stroke launcherStroke = servo) | 320 | `servo.wav` (yours) | `modules/emoji/EmojiPicker.qml:201` |
| Emoji picker plate pulled back into the bottom frame | closes (Drive in) | 210 | `drawer-in.wav` (yours) | `modules/emoji/EmojiPicker.qml:201` |
| Emoji picker console power-on flicker | opens (strike.restart() in open(), EmojiPicker.qml:102) | 185 | `servo.wav` (yours) | `modules/emoji/EmojiPicker.qml:275` |
| Emoji picker console powering on | opens (strike.restart() at :102) | 185 | `servo.wav` (yours) | `modules/emoji/EmojiPicker.qml:275` |
| Emoji skin-tone swatch diamond scaling up 0.8->1 when selected (and down when deselected) | switch (tone swatch clicked) | 140 | `tick.wav` (yours) | `modules/emoji/EmojiPicker.qml:534` |
| Emoji skin-tone swatch scaling up when chosen (0.8 -> 1) | skin tone swatch clicked | 140 | `tick.wav` (yours) | `modules/emoji/EmojiPicker.qml:534` |
| Emoji glyph grid scroll coast | touchpad scroll / fingers lift | follows | none | `modules/emoji/EmojiPicker.qml:587` |

## files

| Animation | When | ms | Sound file | Where |
|---|---|---|---|---|
| Files header menu bar sliding out to the right of the menu key (menuSlot width 0 -> menuBar width, clipped) | opens/closes: menu key clicked (root.menuOut toggled); also closes when a menu i | 260 | `key-down.wav` (yours), `key-up.wav` (yours) | `modules/files/FilesPane.qml:419` |
| Eject key icon on a mounted place spinning (progress_activity, 0 -> 360, infinite loop) while it mounts or unmounts | place.doing !== "" (mount/unmount in progress) and the eject key is visible | 900 | `tick.wav` (yours) | `modules/files/FilesPane.qml:697` |
| Files embedded terminal tray rising from the bottom / dropping away (implicitHeight 0 <-> upHeight, clipped) | opens/closes: `open` toggled; disabled while the splitter is being dragged | 260 | `dismiss.wav` (yours), `lift.wav` (yours) | `modules/files/FilesTerminal.qml:45` |

## fuelmap

| Animation | When | ms | Sound file | Where |
|---|---|---|---|---|
| Fuel map line dragged along by the fingers/touchscreen | steering (touchpad drift or touchscreen DragHandler, line 1239) | follows | `tick.wav` (yours) | `modules/fuelmap/FuelMapWindow.qml:172` |
| Fuel map line gliding along to the picked card | card picked (arrows, Tab, Home/End, hover) | 180 | `tick.wav` (yours) | `modules/fuelmap/FuelMapWindow.qml:182` |
| Fuel map line gliding onto the picked card | picked card changes by keys/click (not while steered by fingers) | 180 | `tick.wav` (yours) | `modules/fuelmap/FuelMapWindow.qml:182` |
| Fuel map zooming back into the chosen workspace card and going (line glides onto card, zoom shrinks, fade) | card picked / fingers lift / dismissed by hand (go(), every way out) | 340 | `panel-in.wav` (yours) | `modules/fuelmap/FuelMapWindow.qml:228` |
| Fuel map exit: line gliding onto the chosen card | go()/back(): card chosen, Enter, digit, dismiss, swipe landed | 200 | `panel-in.wav` (yours) | `modules/fuelmap/FuelMapWindow.qml:231` |
| Fuel map exit: zooming into the chosen card until it is the screen | go()/back() (same exit ParallelAnimation) | 340 | `panel-in.wav` (yours) | `modules/fuelmap/FuelMapWindow.qml:238` |
| Fuel map exit: fading away (when the card is on another screen) | go() to a workspace on another monitor | 340 | `panel-in.wav` (yours) | `modules/fuelmap/FuelMapWindow.qml:248` |
| Fuel map zooming out of the screen into the line of workspace cards | opened by hand (Component.onCompleted, line 315); also reopen while zooming back | 300 | `panel-out.wav` (yours) | `modules/fuelmap/FuelMapWindow.qml:259` |
| Fuel map zoom following the fingers' rise (touchpad gesture) | opened and held by a touchpad swipe (FrameAnimation easing toward fingerZoom) | follows | none | `modules/fuelmap/FuelMapWindow.qml:273` |
| Fuel map following the four-finger swipe up (zoom eased to finger height) | touchpad four-finger swipe up (gesture-steered open) | follows | `panel-out.wav` (yours) | `modules/fuelmap/FuelMapWindow.qml:273` |
| Fuel map coming back out when reopened mid-close (zoom from current -> 1) | FuelMap.show() while it is zooming back in (reopen signal) | 300 | none | `modules/fuelmap/FuelMapWindow.qml:391` |
| Fuel map picked card growing larger (others shrinking a little) | card picked/aimed changes | 180 | `tick.wav` (yours) | `modules/fuelmap/FuelMapWindow.qml:748` |
| Fuel map card growing (picked) / shrinking (others) on the line | picked card changes | 180 | `tick.wav` (yours) | `modules/fuelmap/FuelMapWindow.qml:748` |

## grapher

| Animation | When | ms | Sound file | Where |
|---|---|---|---|---|
| Coast on grapher shelf list | touchpad scroll / coast after lift | 1000 | none | `modules/grapher/Grapher.qml:558` |
| Coast on grapher list | touchpad scroll / coast after lift | 1000 | none | `modules/grapher/Grapher.qml:627` |
| Grapher paper panned and zoomed (bitmap shifted/scaled until redrawn) | drag, wheel or pinch on the plot | follows | none | `modules/grapher/Plot.qml:183` |

## idle

| Animation | When | ms | Sound file | Where |
|---|---|---|---|---|
| Vigilance countdown rod shrinking (width) as the count runs out | each second of the countdown (Idle.left changes) | 240 | `tick.wav` (yours) | `modules/idle/Vigilance.qml:129` |
| Idle vigilance countdown bar shrinking | each second of the countdown | 240 | `tick.wav` (yours) | `modules/idle/Vigilance.qml:129` |
| Vigilance plate power-on flicker (centre of each screen) | opens (idle warning begins; running: true on creation) | 185 | `advisory.wav` (yours) | `modules/idle/Vigilance.qml:64` |
| Idle vigilance warning plate powering on | idle warning starts (Idle.counting; window created) | 185 | `advisory.wav` (yours) | `modules/idle/Vigilance.qml:64` |

## launcher

| Animation | When | ms | Sound file | Where |
|---|---|---|---|---|
| Coast scroll momentum on command list | touchpad scroll / coast after lift | 1000 | none | `modules/launcher/CommandDeck.qml:485` |
| Command deck wallpaper thumbnail fading in once loaded | thumbnail image becomes Ready (appears) | 160 | none | `modules/launcher/CommandDeck.qml:555` |
| Coast scroll momentum on command grid | touchpad scroll / coast after lift | 1000 | none | `modules/launcher/CommandDeck.qml:609` |
| Launcher console power-on flicker (opacity 0->0.85->0.15->1) | opens (strike.restart() in open(), Launcher.qml:184) | 185 | `launcher-out.wav` (yours) | `modules/launcher/Launcher.qml:1132` |
| Coast on launcher results list (id coast) | touchpad scroll / coast after lift | 1000 | none | `modules/launcher/Launcher.qml:1443` |
| Launcher plate dragged by hand out of the slot (reveal follows pointer) | drag on the slot handle | follows | none | `modules/launcher/Launcher.qml:259` |
| Launcher plate, up out of the bottom frame (reveal 0->1) | opens (isOpen true; also released from a hand drag past 0.3 / flung up) | 320 | `launcher-out.wav` (yours), `servo.wav` (yours) | `modules/launcher/Launcher.qml:822` |
| Launcher plate, pulled back down into the bottom frame (reveal ->0) | closes (isOpen false; also released from a hand drag) | 210 | `launcher-in.wav` (yours), `drawer-in.wav` (yours) | `modules/launcher/Launcher.qml:822` |

## lock

| Animation | When | ms | Sound file | Where |
|---|---|---|---|---|
| Lock board (header, console, core panel, clock) coming up on the shut doors | doors closing: opacity bound to the last 20% of the door stroke (shut 0.8..1) | 126 | `door-close.wav` (yours) | `modules/lock/LockSurface.qml:126` |
| Lock board fading off the doors before they open | unseal (Behavior enabled while unsealing) | 140 | `door-open.wav` (yours) | `modules/lock/LockSurface.qml:129` |
| Lock board fading back in on the shut doors after waking | wake from sleep (sleeping -> false with shut = 1) | 140 | none | `modules/lock/LockSurface.qml:129` |
| Lock blast doors slammed shut going to sleep (even from part way) | logind PrepareForSleep while doors still open or closing (sleepDoorMs) | 150 | `door-slam.wav` (yours) | `modules/lock/LockSurface.qml:41` |
| Lock blast doors (top and bottom plates sliding together over the screen), sealing | lock seals (Lock.seal; drive() at LockSurface.qml:34 on wantChanged) | 630 | `door-close.wav` (yours) | `modules/lock/LockSurface.qml:51` |
| Lock blast doors sliding apart, unsealing | good passkey/finger/face: Auth succeeded -> grant timer 350ms -> Lock.unseal | 630 | `door-open.wav` (yours) | `modules/lock/LockSurface.qml:51` |
| Newest fuel rod appearing in its channel in the passkey field | key typed (rod becomes loaded) | 140 | `passkey.wav` (yours) | `modules/lock/Passkey.qml:122` |
| Passkey field body shaking side to side | passkey rejected (Auth.rejected -> shake) | 290 | `auth-fail.wav` (yours), `lockout.wav` (yours) | `modules/lock/Passkey.qml:196` |
| Session containment doors sliding shut over every screen | shutdown/logout (Session.closing true) | 630 | `door-close.wav` (yours) | `modules/lock/SessionDoors.qml:62` |
| Session containment doors sliding open again | session still here after the backstop (Session.closing false) | 630 | `door-open.wav` (yours) | `modules/lock/SessionDoors.qml:62` |
| Containment (blast) doors shutting over every screen (shut 0 -> 1) | Session.depart(): shutdown/logout/SCRAM (Session.closing = true) | 630 | `door-close.wav` (yours), `scram.wav` (yours), `alarm.wav` (yours) | `modules/lock/SessionDoors.qml:62` |
| Containment doors opening again (shut 1 -> 0) | Session backstop timer: session still here (scram test after 1.5 s, failed comma | 630 | `door-open.wav` (yours) | `modules/lock/SessionDoors.qml:62` |

## mimic

| Animation | When | ms | Sound file | Where |
|---|---|---|---|---|
| Mimic panel board grid powering on (flicker up) | mimic panel opens | 185 | `panel-out.wav` (yours) | `modules/mimic/MimicPanel.qml:154` |
| Mimic panel workspace board grid powering on (opacity strike/dip/hold) | mimic overview opens (Mimic.open true; window created) | 185 | `panel-out.wav` (yours) | `modules/mimic/MimicPanel.qml:154` |
| Mimic panel window in hand following the pointer | window thumbnail dragged past 6 px | follows | `lift.wav` (yours) | `modules/mimic/MimicPanel.qml:340` |
| Mimic panel: dragged window picture riding under the pointer | window thumbnail dragged past 6 px / dropped on another board | follows | `lift.wav` (yours), `drop.wav` (yours) | `modules/mimic/MimicPanel.qml:342` |

## netmon

| Animation | When | ms | Sound file | Where |
|---|---|---|---|---|
| NetMon pane TERMINATE hold button: progress fill then drain | press and hold TERMINATE (HoldButton) | 900 | `hold-charge.wav` (yours), `hold-fire.wav` (yours), `rod-in.wav` (yours) | `modules/netmon/NetMonPane.qml:1089` |
| Coast on netmon view and side flick (also NetMonPane.qml:655 sideFlick) | touchpad scroll / coast after lift | 1000 | none | `modules/netmon/NetMonPane.qml:507` |

## notifications

| Animation | When | ms | Sound file | Where |
|---|---|---|---|---|
| Notification card sliding right under a two-finger swipe (travel Translate, fading to 0.4) | horizontal swipe (Behavior disabled while swiping) | follows | none | `modules/notifications/Card.qml:43` |
| Notification card sliding off to its full width on swipe dismiss | swipe passes a third of the width | 260 | `dismiss.wav` (yours) | `modules/notifications/Card.qml:43` |
| Notification card snapping back to x 0 | swipe ends short (settle timer) | 260 | none | `modules/notifications/Card.qml:43` |
| Notification log card sliding out to the right when removed | notification dismissed | 210 | `dismiss.wav` (yours) | `modules/notifications/Log.qml:248` |
| Notification log cards closing up (y) | card added/removed | 260 | none | `modules/notifications/Log.qml:256` |
| Coast on notification log list | touchpad scroll / coast after lift | 1000 | none | `modules/notifications/Log.qml:264` |
| Notification log drawer sliding out of the top-right frame (Drive out) | opens | 280 | `glitch.wav` (yours) | `modules/notifications/Log.qml:71` |
| Notification log drawer pulled back into the frame (Drive in) | closes | 210 | `drawer-in.wav` (yours) | `modules/notifications/Log.qml:71` |
| Notification popup card sliding in from the right edge (x from cardWidth+24 -> 0) | new notification popup | 300 | `notify.wav` (yours) | `modules/notifications/Popups.qml:64` |
| Notification popup card sliding back out to the right | popup expires or is dismissed | 210 | `dismiss.wav` (yours) | `modules/notifications/Popups.qml:74` |
| Notification popups closing up (y) | popup added/removed | 260 | none | `modules/notifications/Popups.qml:83` |

## osd

| Animation | When | ms | Sound file | Where |
|---|---|---|---|---|
| OSD level gauges plate sliding out of the right frame (Drive out) | opens (level change, hover dwell) | 280 | `panel-out.wav` (yours), `osd-out.wav` (yours) | `modules/osd/Osd.qml:122` |
| OSD level gauges plate pulled back into the frame (Drive in) | closes (hide timer) | 210 | `panel-in.wav` (yours), `osd-in.wav` (yours) | `modules/osd/Osd.qml:122` |

## osk

| Animation | When | ms | Sound file | Where |
|---|---|---|---|---|
| On-screen keyboard board moved by header drag / two-finger touchpad glide | drag or touchpad scroll on the board (moveTo, Keyboard.qml:190) | follows | none | `modules/osk/Keyboard.qml:199` |
| On-screen keyboard dragged by its grip / two fingers | grip DragHandler (also two-finger move at :664, wheel at :209) | follows | none | `modules/osk/Keyboard.qml:396` |
| On-screen keyboard board fading in and sliding up 28px (reveal 0->1) | opens (Osk.shown true) | 260 | `glitch.wav` (yours) | `modules/osk/Keyboard.qml:48` |
| On-screen keyboard board fading out and sliding down 28px (reveal ->0) | closes (Osk.shown false) | 260 | `drawer-in.wav` (yours) | `modules/osk/Keyboard.qml:48` |
| On-screen keyboard coming up: plate fades in and rises 28 px | Osk.shown true (opacity/Translate bound to reveal at :185-187) | 260 | `glitch.wav` (yours) | `modules/osk/Keyboard.qml:48` |
| On-screen keyboard going away: plate fades out and drops 28 px | Osk.shown false | 260 | `drawer-in.wav` (yours) | `modules/osk/Keyboard.qml:48` |

## planner

| Animation | When | ms | Sound file | Where |
|---|---|---|---|---|
| Coast on planner list | touchpad scroll / coast after lift | 1000 | none | `modules/planner/PlannerPane.qml:742` |
| Coast on planner subscriptions list | touchpad scroll / coast after lift | 1000 | none | `modules/planner/PlannerPane.qml:833` |

## plantroom

| Animation | When | ms | Sound file | Where |
|---|---|---|---|---|
| Coast on plant room generations list | touchpad scroll / coast after lift | 1000 | none | `modules/plantroom/PlantPane.qml:277` |
| Coast on plant room diff list | touchpad scroll / coast after lift | 1000 | none | `modules/plantroom/PlantPane.qml:395` |
| Coast on plant room inputs list | touchpad scroll / coast after lift | 1000 | none | `modules/plantroom/PlantPane.qml:482` |

## polkit

| Animation | When | ms | Sound file | Where |
|---|---|---|---|---|
| Polkit auth plate body power-on flicker (declared, but never started: no running/start, so it does not play) | opens (polkit request) - inert as written | 185 | `advisory.wav` (yours) | `modules/polkit/AuthPlate.qml:130` |
| Polkit authorisation plate body powering on (dead: PowerOn has no running/id, never started) | never runs (plate appears at once when Polkit.shown) | 185 | `advisory.wav` (yours) | `modules/polkit/AuthPlate.qml:130` |

## popouts

| Animation | When | ms | Sound file | Where |
|---|---|---|---|---|
| Coast on alarm panel scroll | touchpad scroll / coast after lift | 1000 | none | `modules/popouts/AlarmPanel.qml:354` |
| Alarm panel report tray sliding out past the panel edge (shown) | opens (a tile selected) | 260 | `tray-out.wav` (yours) | `modules/popouts/AlarmPanel.qml:48` |
| Alarm panel report tray sliding back in | closes (selection cleared) | 260 | `tray-in.wav` (yours) | `modules/popouts/AlarmPanel.qml:48` |
| Audio panel chevron icon rotating 0 <-> 180 | inputs fold-out toggled | 260 | `tab.wav` (yours) | `modules/popouts/AudioPanel.qml:217` |
| Audio panel inputs fold-out plate sliding out from under the panel's right edge (shown) | opens/closes (chevron clicked) | 260 | `tab.wav` (yours) | `modules/popouts/AudioPanel.qml:27` |
| Audio panel per-app peak meter bar width | peak level changes | 60 | none | `modules/popouts/AudioPanel.qml:445` |
| Battery panel generator ArcGauge needle sweep (shown) | Generator.watts changes | 900 | none | `modules/popouts/BatteryPanel.qml:365` |
| Channels list row hold-to-rod fill bar growing across the row (progress) | press and hold on an own channel | 900 | `hold-charge.wav` (yours) | `modules/popouts/ChannelsList.qml:169` |
| Channels popout row: hold-to-rod progress bar filling | press and hold on one of your own channel rows | 900 | `hold-charge.wav` (yours) | `modules/popouts/ChannelsList.qml:169` |
| Channels list row fill bar draining back | released early / cancelled / after the rod goes in | 260 | none | `modules/popouts/ChannelsList.qml:182` |
| Channels popout row: progress bar draining back after the rod goes in (or on release) | hold completes (Channels.insertRod) or released early | 260 | `hold-charge.wav` (yours), `rod-scram.wav` (yours), `rod-in.wav` (yours) | `modules/popouts/ChannelsList.qml:182` |
| Core monitor Gauge needles/arcs sweep (shown) | gauge value changes | 900 | none | `modules/popouts/CoreMonitor.qml:441` |
| Notification popout line sliding right with a two-finger swipe (travel) | horizontal swipe (Behavior disabled while swiping) | follows | none | `modules/popouts/NotifPanel.qml:101` |
| Notification popout line snapping back to x 0 / sliding off to its full width when dismissed | swipe ends (settle timer) or passes a third of the width (dismiss) | 260 | none | `modules/popouts/NotifPanel.qml:101` |
| Bar popout drawer (MachinedPlate), sliding out from under the bar (clipper width/height x reveal) | opens (isOpen true; drive() at Popouts.qml:106) | 300 | `glitch.wav` (yours) | `modules/popouts/Popouts.qml:254` |
| Bar popout drawer, pulled back under the bar | closes (isOpen false) | 210 | `drawer-in.wav` (yours) | `modules/popouts/Popouts.qml:254` |
| Popout plate lock-on stutter (GlitchHit.hit: 1px kick, flicker 0.94 -> 0.98 -> 1, one tear) | open stroke finishes (glitch.hit()) | 55 | none | `modules/popouts/Popouts.qml:262` |
| Popout plate width resize | panel content changes size while fully out (reveal > 0.99) | 260 | none | `modules/popouts/Popouts.qml:286` |
| Popout plate height resize | panel content changes size while fully out | 260 | none | `modules/popouts/Popouts.qml:290` |
| Popout plate moves along a vertical bar to the new anchor item (animatedY) | hover/switch to another bar item while out | 260 | none | `modules/popouts/Popouts.qml:302` |
| Popout plate moves along a horizontal bar to the new anchor item (animatedX) | hover/switch to another bar item while out | 260 | none | `modules/popouts/Popouts.qml:341` |
| Popout plate glitch burst: for the first 120 ms of the stroke the plate is stepped on a 2px grid with echo/stray/speck/tear artefacts and... | while the open/close stroke runs (moving: stroke.running) | 120 | `glitch.wav` (yours) | `modules/popouts/Popouts.qml:449` |
| Coast on popout scroller | touchpad scroll / coast after lift | 1000 | none | `modules/popouts/Popouts.qml:470` |
| Popout panel content crossfade out/in when switching panels (loader opacity) | switch to another panel while open (swapTimer at Popouts.qml:580) | 140 | none | `modules/popouts/Popouts.qml:533` |
| Panel content inside the popout strikes up like a display (PowerOn, opacity 0 -> 0.85 -> 0.6 -> 1) | a panel loads (open or switch; strike.restart() at Popouts.qml:493) | 185 | none | `modules/popouts/Popouts.qml:561` |
| Update panel terminal tray sliding out past the panel edge (shown) | opens (REBUILD / UPDATE INPUTS run starts) | 260 | `tray-out.wav` (yours) | `modules/popouts/UpdatePanel.qml:60` |
| Update panel terminal tray sliding back in | closes (run ends, session null) | 260 | none | `modules/popouts/UpdatePanel.qml:60` |

## processes

| Animation | When | ms | Sound file | Where |
|---|---|---|---|---|
| Coast on process view | touchpad scroll / coast after lift | 1000 | none | `modules/processes/ProcessesPane.qml:297` |
| Processes pane SCRAM hold button: progress fill then drain | press and hold SCRAM (HoldButton fill components/HoldButton.qml:57, drain :71 26 | 900 | `hold-charge.wav` (yours), `rod-scram.wav` (yours), `hold-fire.wav` (yours) | `modules/processes/ProcessesPane.qml:539` |

## radios

| Animation | When | ms | Sound file | Where |
|---|---|---|---|---|
| Coast on bluetooth left pane | touchpad scroll / coast after lift | 1000 | none | `modules/radios/BluetoothPane.qml:298` |
| Coast on bluetooth device list | touchpad scroll / coast after lift | 1000 | none | `modules/radios/BluetoothPane.qml:522` |
| Coast on network device list | touchpad scroll / coast after lift | 1000 | none | `modules/radios/NetworkPane.qml:493` |
| Coast on network profile list | touchpad scroll / coast after lift | 1000 | none | `modules/radios/NetworkPane.qml:603` |
| Coast on network profile editor | touchpad scroll / coast after lift | 1000 | none | `modules/radios/NetworkPane.qml:974` |

## services

| Animation | When | ms | Sound file | Where |
|---|---|---|---|---|
| SCRAM window-close burst drawn by the Hyprland plugin (picture tears, folds to a line and a dot) | window closes (plugin's scram>> event, Hypr.qml:707) | 650 | `glitch.wav` (yours) | `services/Hypr.qml:115` |
| Hyprland's own workspace slide (switched off for an instant switch) | workspace focus changes (focusWorkspace; instant for the fuel map) | follows | `tick.wav` (yours) | `services/Hypr.qml:266` |
| Mimic panel closing (no closing motion: window unloaded at once) | Mimic.open false | follows | `panel-in.wav` (yours) | `services/Mimic.qml:17` |
| Cheatsheet closing (no closing motion: window unloaded at once) | ShellState.cheatsheetOpen false | follows | `panel-in.wav` (yours) | `services/Sounds.qml:422` |

## settings

| Animation | When | ms | Sound file | Where |
|---|---|---|---|---|
| Settings ALL table scroll coast | touchpad scroll / fingers lift | follows | none | `modules/settings/AllTable.qml:212` |
| Settings field-row highlight flash (secondaryContainer rectangle fades in, holds, fades out) on the setting jumped to | desk.reveal(key) sets flashKey (outline tree leaf click, ALL table double-click, | 1320 | `tick.wav` (yours) | `modules/settings/FieldRow.qml:57` |
| Settings list editor rows scroll coast | touchpad scroll / fingers lift | follows | none | `modules/settings/ListEditor.qml:185` |
| Settings map editor table scroll coast | touchpad scroll / fingers lift | follows | none | `modules/settings/MapEditor.qml:186` |
| Settings outline tree scroll coast | touchpad scroll / fingers lift | follows | none | `modules/settings/OutlineTree.qml:219` |
| Scheme editor colour list scroll coast | touchpad scroll / fingers lift | follows | none | `modules/settings/SchemeEditor.qml:409` |
| Scheme editor side list scroll coast | touchpad scroll / fingers lift | follows | none | `modules/settings/SchemeEditor.qml:732` |
| Settings combo box drop-down list scroll coast | touchpad scroll / fingers lift | follows | none | `modules/settings/SetCombo.qml:145` |
| Settings menu rows scroll coast | touchpad scroll / fingers lift | follows | none | `modules/settings/SetMenu.qml:201` |
| Settings toggle switch thumb, sliding along its slot (ON/OFF) | switch toggled (Behavior on x; disabled while held down) | 140 | `lever-off.wav` (yours), `lever-on.wav` (yours) | `modules/settings/SetSwitch.qml:46` |
| Settings section tab bar scroll coast | touchpad scroll / fingers lift (mouse wheel steps tabs instantly via positionVie | follows | none | `modules/settings/SetTabBar.qml:35` |
| Settings main pane scroll coasting after touchpad fingers lift | two-finger scroll / fingers lift (Coast FrameAnimation, components/Coast.qml:232 | follows | none | `modules/settings/SettingsWindow.qml:828` |

## shiftlog

| Animation | When | ms | Sound file | Where |
|---|---|---|---|---|
| Shift log scroll coasts (pad, list, rack) | touchpad scroll / fingers lift (also :417, :817) | follows | none | `modules/shiftlog/ShiftLogPane.qml:347` |
| Coast on shift log list | touchpad scroll / coast after lift | 1000 | none | `modules/shiftlog/ShiftLogPane.qml:417` |
| Coast on shift log rack | touchpad scroll / coast after lift | 1000 | none | `modules/shiftlog/ShiftLogPane.qml:817` |
| Shift log SCRAP hold key's fill bar charging across | press and hold the card's SCRAP key | 700 | `hold-charge.wav` (yours), `hold-fire.wav` (yours) | `modules/shiftlog/ShiftLogPane.qml:922` |
| Shift log SCRAP hold key: progress fill growing | press and hold SCRAP (MiniHold at :1405) | 700 | `hold-charge.wav` (yours) | `modules/shiftlog/ShiftLogPane.qml:922` |
| Shift log SCRAP hold key's fill bar draining back | released early (or after firing) | 260 | none | `modules/shiftlog/ShiftLogPane.qml:936` |
| Shift log SCRAP hold key: progress fill draining | hold completes (fires) or released early | 260 | `hold-charge.wav` (yours), `hold-fire.wav` (yours) | `modules/shiftlog/ShiftLogPane.qml:936` |

## shutter

| Animation | When | ms | Sound file | Where |
|---|---|---|---|---|
| Shutter sight overlay (crosshair, legend, readouts) appearing over the frozen screen | shutter armed and frozen copy ready | 140 | `freeze.wav` (yours) | `modules/shutter/Exposure.qml:146` |
| Shutter sight overlay going away as the shot is taken | shot taken (win.shot true) | 140 | `shutter.wav` (yours) | `modules/shutter/Exposure.qml:146` |
| Shutter legend plate fading out of the pointer's way | pointer near the legend or dragging a region (opacity 1 <-> 0.12) | 140 | none | `modules/shutter/Exposure.qml:338` |
| Shutter blades closing over the shot rect (top and bottom halves) | shot taken (take -> blades.start) | 70 | `shutter.wav` (yours) | `modules/shutter/Exposure.qml:480` |
| Shutter blades opening again | after the blades close (same SequentialAnimation) | 90 | `shutter.wav` (yours) | `modules/shutter/Exposure.qml:487` |
| Shutter flash over the shot fading out | after the blades open (opacity 0.7 -> 0) | 200 | `shutter.wav` (yours) | `modules/shutter/Exposure.qml:499` |
| Darkroom preview plate arriving with a glitch lock-on (one tear and a flicker) | preview window opens (Component.onCompleted -> arrive.hit(), Preview.qml:1337) | 55 | none | `modules/shutter/Preview.qml:1331` |
| Darkroom (Exposure preview) retouching trays sliding out from under the plate's sides (tool tray and ink tray) | edit mode on (setEditing(true), E key) | 260 | `tray-out.wav` (yours) | `modules/shutter/Preview.qml:402` |
| Darkroom retouching trays sliding back in under the plate | edit mode off (setEditing(false)) | 260 | `tray-in.wav` (yours) | `modules/shutter/Preview.qml:402` |

## switcher

| Animation | When | ms | Sound file | Where |
|---|---|---|---|---|
| Window switcher console power-on flicker | opens (running when root.loaded) | 185 | `tick.wav` (yours) | `modules/switcher/Switcher.qml:183` |
| Window switcher console powering on | switcher opens (running once loaded) | 185 | `tick.wav` (yours) | `modules/switcher/Switcher.qml:183` |
| Window switcher grid scroll coast | touchpad scroll / fingers lift | follows | none | `modules/switcher/Switcher.qml:337` |

## toasts

| Animation | When | ms | Sound file | Where |
|---|---|---|---|---|
| Toast countdown rod running down (width by remaining/timeout) | while a timed toast is up | follows | none | `modules/toasts/ToastStack.qml:158` |
| Toast rising up from under the frame edge (lift 90px -> 0) | toast added | 300 | `toast-info.wav` (yours) | `modules/toasts/ToastStack.qml:177` |
| Toast dropping back under the frame and fading (lift -> 90px, opacity -> 0) | toast removed (clicked or timed out) | 210 | `dismiss.wav` (yours) | `modules/toasts/ToastStack.qml:187` |
| Remaining toasts closing up (y) | a toast added/removed | 260 | none | `modules/toasts/ToastStack.qml:201` |
| Toast stack sliding sideways to clear a drawer (x) | a drawer crowds the stack / leaves | 260 | none | `modules/toasts/ToastStack.qml:55` |

## tools

| Animation | When | ms | Sound file | Where |
|---|---|---|---|---|
| Tool rack plate (Toolbox panel) fading in and scaling up 0.94 -> 1 (opacity = reveal, scale = 0.94 + 0.06*reveal), and back out | opens/closes: isOpen toggled (toggle/open/close/clipboard IPC, Escape, click out | 170 | `drawer-in.wav` (yours), `glitch.wav` (yours) | `modules/tools/Toolbox.qml:399` |
| Tool rack body powering on like a tube display (PowerOn: opacity 0 -> 0.85 -> 0.15 dip -> pause -> 1) | opens: strike.restart() in open() | 185 | `glitch.wav` (yours) | `modules/tools/Toolbox.qml:579` |
| Tool key cap driving down onto its skirt (cap y 0 -> s(3)) and springing back | press/release on a tool key (tkMouse.pressed) | 140 | none | `modules/tools/Toolbox.qml:960` |

## units

| Animation | When | ms | Sound file | Where |
|---|---|---|---|---|
| Coast on units list | touchpad scroll / coast after lift | 1000 | none | `modules/units/UnitsPane.qml:172` |
| Units pane STOP hold button: progress fill then drain | press and hold STOP (HoldButton) | 900 | `hold-charge.wav` (yours), `hold-fire.wav` (yours), `ack.wav` (yours) | `modules/units/UnitsPane.qml:368` |
| Coast on units journal | touchpad scroll / coast after lift | 1000 | none | `modules/units/UnitsPane.qml:433` |

