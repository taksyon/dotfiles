Scriptable annunciator and lamps: toast post exists, but scripts can't trip an alarm window or light a bar lamp. alarms trip <key> <legend> <text> and alarms clear <key> would let the blank spare windows show backup failures, VPN drops or CI results.

Idle management ("vigilance device"): the shell relies on hypridle. It could own idle itself: dim, lock, screen off, sleep, with a "press to acknowledge" countdown before locking. Keep-awake already exists to pair with it.

Displays window: arrangement, scale, refresh and mirroring over Hyprland, in the style of the network window. Add DDC brightness for external monitors, which the README lists as not covered.

Tablet controls for yoga9i: auto-rotate and a rotation lock lever on the control panel, plus tablet-mode detection to bring up the on-screen keyboard.

Battery charge limit: a Lenovo conservation-mode switch on the power supply panel, and a longer charge history from UPower. Writing the limit needs root, so it needs a small helper like the GPU sampler.

VPN on the network panel: WireGuard/Proton state as a lamp and a lever, and a "VPN dropped" alarm.


Units window: SAFETY SYSTEM FAULT names a failed unit but you can't restart it or read its log from there. A window over systemd with restart, stop and the unit's journal would fix that.

Storage window ("spent fuel pool"): STORAGE POOL LEVEL HI says a disk is full; a directory treemap would show what filled it.

Full process window: fuel channels show the top eight. A full list would add search, a tree view, per-process history and a choice of signal.

Window panel actions: the active-window panel only shows details. Add float, pin, fullscreen, move to workspace and kill.

New apps
Shift log: an operator's logbook: timestamped notes per day, tied to the calendar, with a quick-entry line in the launcher (:log fixed the dongle). Pair it with a work orders list (to-dos as tag-out cards).

Workspace overview ("mimic panel"): every workspace as a board of live window pictures, with drag to move. The switcher already captures windows.

Calendar sync: the calendar is local only. Read-only ICS/CalDAV subscriptions would be the cheap first step.

More tool-rack instruments: QR read from a screen region and QR made from the clipboard, a screen ruler, a magnifier, and a screenshot/recording archive browser.

Scheme from wallpaper: generate a scheme from the current image through gen-schemes.py's logic, offered in :scheme.

Live wallpaper: the core drawn on the background layer, reacting to load, as an alternative to an image.

Training simulator: an original mini-game on the dashboard: hold k_eff at 1 with rods and coolant while faults are thrown at you, reusing the dials, annunciator and horn.

World clocks and wake alarms: on the clock panel; the timer only counts down, and reminders are the only time-of-day trigger.

File manager

make option for panel bar to be twice as wide/configurable width to accomodate status bar items

add option for bar to be on right instead of left