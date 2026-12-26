<!-- docs/criticality-shell-design.md -->
# Criticality shell: long-term design plan

Written 2026-12-24, against shell main `f444839`. This lives in the
dotfiles repo, not the shell's, because the shell still leans on things
here: the Hyprland config it is started from (`hypr/criticality.lua`
inside the shell, loaded by this repo's Hyprland setup), the Home Manager
module and its rebuild restart (`nix/home/main-user/programs/criticality-shell/`),
the packaging (`nix/pkgs/criticality-shell/nix/`), and the user's
`shell.json`. When the shell stands alone, this moves into its `docs/`.

The goal: heavy apps that still feel instant, features that are cheap to
add, workflows (agents plus the rig) that finish in minutes, and CPU use
that stays low without anyone having to watch it.

## 1. Where things stand

- **One process does everything.** `crit-shell -d` (started by
  `hypr/criticality.lua`) is one Quickshell process, about 930 MB RSS:
  the bar, the frame and its plates, the lock screen, notifications, the
  polkit agent, global shortcuts, and every app window (editor,
  assistant, grapher, files, shift log...). One QML engine, one GUI
  thread. A slow app stalls the bar; a crash takes down the desktop.
- **One screen-sized frame window.** `modules/drawers/ContentWindow.qml`
  holds the frame, bar, popouts, dashboard, launcher, plates, toasts and
  popups in one layer surface per screen. Anything that changes in it
  redraws the whole surface. The way out already exists and works:
  small overlay surfaces (`components/Lift.qml`, `components/AmbientWindow.qml`)
  for whatever moves. The dashboard core moved into one on 2026-12-24 and
  the shell's CPU on the rig went from about 231% to 93% with the
  dashboard down.
- **QML does data work.** Long lists are `Column` plus `Repeater` over JS
  arrays (the assistant transcript, shift log cards), text is re-split
  and re-created as it streams, big JSON is stringified on the GUI thread
  (`Assistant.save()`, "megabytes"), and several services parse process
  output in JS every 2 s.
- **The rig is good but slow.** About 425 checks, 15 to 20 min at `-j 2`.
  One group (`check_windows.py`, 96 checks on one rig, about 440 s) is
  the critical path: no `-j` gets under about 7.5 min while it stays
  whole. `--changed` falls back to the whole suite for anything in
  `components/`, `config/`, `modules/drawers/` and about 14 singletons.
- **Files are big.** `services/Assistant.qml` 2725 lines,
  `AssistantPane.qml` 2421, `ContentWindow.qml` 2271, `EditorPane.qml`
  2050, `Config.qml` 1958. Agents reread thousands of lines per edit, and
  parallel agents collide in the same file.

QML itself is not the problem. Qt Quick is a good view layer; what costs
CPU and time is how work is placed. The plan below keeps QML for views
and moves everything else to where it is cheap.

## 2. Rules for every change from now on

These are the rules a feature is reviewed against. Each has a rig check
or a budget behind it (section 5), so nobody has to remember them.

1. **QML draws; C++ computes.** Parsing, sorting, diffing, file and
   process I/O, and anything over a few hundred items go in the plugin
   (`plugin/src`), exposed as properties, signals and models. JS in QML
   is glue: bindings, small transforms, event handling.
2. **Nothing ticks unseen.** A Timer, FrameAnimation or polling Process
   runs only while something visible consumes it (the dashboard core's
   rule: on screen, not locked, screens on). Shared clocks (`Pulse`,
   `Time`) run only while they have consumers, at the precision shown
   (minutes unless seconds are on screen).
3. **Moving parts live in small surfaces.** Anything that changes faster
   than about 1 Hz while the desktop is otherwise still goes in a
   `Lift`/`AmbientWindow` overlay, or steps on the slow `Pulse` tick. The
   frame window may redraw on user action and on rare events only.
4. **Lists are views over models.** Over about 50 rows: `ListView` (with
   `reuseItems`) over a model. Streamed or over a few hundred rows: a C++
   `QAbstractListModel`, updated with `dataChanged` on the rows that
   changed, never rebuilt.
5. **Nothing heavy on the GUI thread.** Writes of more than a few KB,
   JSON of more than a few KB, and process-output parsing go to a worker
   (QtConcurrent in the plugin) or become appends instead of rewrites.
6. **Big apps get their own process** (section 3) once they meet the
   criteria there.
7. **State through StateFile, one writer per file.** `services/StateFile.qml`
   already gives whole writes, followed outside edits and refusal while
   unreadable. With several processes, each file has one owning process;
   others read it and ask the owner over IPC to change it.
8. **Files stay small.** Aim under about 800 lines; inline components of
   any size move to their own file. Smaller files narrow `--changed`,
   cut agent reading time, and let parallel agents work without
   conflicts.
9. **Measure, don't guess.** A change that could cost CPU comes with a
   number from the CPU rig (section 5).

## 3. Target architecture: a core shell and app processes

```
                 Hyprland
   +----------------+--------------------------+
   |                |                          |
 core shell      app: editor             app: assistant ...
 (crit-shell)    (crit-shell -p          (each its own Quickshell
  bar, frame,     apps/editor.qml)        process, lazily started)
  plates, lock,
  notifications,     \        |        /
  polkit, keys,       \       |       /
  launcher       IPC (crit-shell ipc -p <app root>)
        \               shared state files (StateFile,
         \              one writer each), shell.json
          \             (core is the only writer)
           +---- the Criticality C++ plugin, loaded by all
```

**Core shell** (today's process, slimmed): the bar, the frame and its
plates, the launcher, the lock screen, notifications, the polkit agent,
global shortcuts, the switcher, the fuel map, the OSD. Everything that is
a layer surface stays here: layer order across processes is map order and
can't be controlled, so layer surfaces never move to an app process.

**App processes**: big xdg-toplevel apps, each its own Quickshell
instance from its own root file (`share/criticality-shell/apps/<app>.qml`,
its own `//@ pragma ShellId criticality-<app>`), sharing the same `qs.*`
modules and the plugin through the wrapper's import paths.

An app gets its own process when at least one holds:
- it streams or holds large data (assistant transcripts, PDFs, logs,
  diffs, a git history);
- it runs heavy work that could stall the bar (LSP, indexing, rendering);
- it has a history of slow resizes or crashes;
- it is rarely open, so not loading it saves memory most of the time.

Candidates, in order: grapher (the experiment: little shared state),
then the editor, the assistant window, and new apps (PDF reader, git
console, journal viewer, diff viewer) are built as app processes from the
start. Small tools (calculator, timer, scratch pad, the tool rack) stay
in the core.

**What has to change first** (blockers found on 2026-12-24):
1. *The service graph.* `components/AppWindow.qml` pulls in `ShellApps`
   and `Windows`, which pull in nearly every service. A second process
   would start a second notification server, polkit agent and set of
   global shortcuts. Fix: a role (`CRITICALITY_ROLE=app`) that keeps
   those services inert outside the core, and a thin `AppWindow` base
   that doesn't need `ShellApps`.
2. *Window keeping across processes.* `Hypr.shellToplevel()` only
   accepts windows whose pid is the core's (`services/Hypr.qml` around
   line 332), and `isOpen` is a core flag. Fix: accept known app pids (or
   a per-app title), and derive `isOpen` from the toplevel or an IPC
   message from the app.
3. *Direct calls.* "Open in the editor" from the files app or the frame,
   toasts raised in an app, the assistant plate driving the same channel
   as the assistant window: these become IPC calls (`editor open`,
   `toast post`, the assistant's IPC).
4. *Lifecycle.* The rebuild restart (`default.nix` around line 98) only
   restarts ShellId `criticality`; `restart.sh` and the kill binds use a
   pkill pattern. App instances need restarting too, and a small
   supervisor role in the core: start on first open
   (`crit-shell -n -d -p .../apps/<app>.qml`), restart if it dies,
   optional idle exit.
5. *One writer for shell.json.* `ShellJson.qml` writes it; only the core
   may. Apps change settings through the core's IPC.

**Cost**: an app process should be about 100 to 200 MB and start in a
few hundred ms once the service graph is cut (a guess until measured).
Apps with expensive state (the editor's buffers, LSP clients) stay alive
once started; light ones may exit when idle.

**The frame window** stays one surface for now. Splitting it into a
surface per plate is the biggest change on this list and touches every
plate; it waits until the CPU rig shows which plates are worth it. The
plates registry (`services/ShellPlates.qml`) is what makes it possible
later: every plate is listed once with its geometry and rules.

## 4. Where the CPU goes today (ranked)

From a read of main on 2026-12-24; to be confirmed by the CPU rig.

| # | Hot spot | Fix direction |
|---|---|---|
| 1 | Assistant streaming: every 100 ms the whole reply is re-split and every block's TextEdit re-created (O(n^2)); in the plate, a full-screen redraw at 10 Hz | C++ block model, only the tail changes; ListView (order my18nwpb8b4wc) |
| 2 | `Assistant.save()`: JSON of every channel and archive on the GUI thread on most turn events | archives in their own file, written only when they change; later a worker (my18nwpb8b4wc) |
| 3 | Dashboard media tape reels: FrameAnimation in the frame window while media plays | own small window, as the core |
| 4 | Core monitor popout: fluid core in the frame window | step on Pulse, or own window |
| 5 | Notification and toast countdown bars: 10 to 20 Hz redraws of the frame window for each popup's timeout | 1 to 4 Hz steps, or the bar in a Lift window |
| 6 | Plant sample every 2 s redraws the frame window | emit only on a visible change; Lift what reads it |
| 7 | Processes: `cat /proc/*/stat` parsed in JS every 2 s | use the existing C++ `ProcMonitor` |
| 8 | NetMon: `ss` plus `/proc/net/dev` parsed in JS every 2 s while open | C++ reader on a worker |
| 9 | Shift log cards: Column plus Repeater rebuilt on every change and keystroke | C++ model with a filter proxy, ListView |
| 10 | Always-on small ticks: Pulse at 5 Hz with no consumer, the clock at seconds with seconds hidden, Radiation at 1 Hz, two `systemctl` spawns a minute | gate on consumers; minute precision; listeners only |

Also: `Time.seconds` bound in the calendar popout and the dashboard's
first page (1 Hz frame redraws while open); geometry bindings over every
plate re-running per frame during slides (`ContentWindow.qml` around
lines 389 to 463).

## 5. Measuring: the CPU rig and budgets

Work order **my18nx70x6l5j** ("Rig: measure CPU per state and fail on
regressions"). The plan for it:

- `tools/rig/checks/check_cpu.py`, its own group, run alone (`-j 1`,
  `tools/rig/run --cpu`), never inside a parallel run: parallel rigs make
  the numbers meaningless.
- For each state (idle desktop; each dashboard page; each app window
  open and idle; the fuel map; resizing a window; the assistant
  streaming a long reply; a workflow running; screens off; locked),
  read `/proc/<pid>/task/*/stat` twice a few seconds apart, and count
  frames per surface if the compositor can report them
  (`WAYLAND_DEBUG=client` commit counts, as `claude/memory/profiling-the-shell.md`
  describes).
- Report the GUI thread on its own: on the rig's software renderer the
  render thread's numbers mean little, the GUI thread's carry over.
- A JSON baseline in the repo with a budget per state. Over budget
  fails; a state that should be still (hidden, locked, screens off) and
  isn't fails. The table is printed, and kept as history so a slow creep
  shows.
- Budgets to start with (GUI thread, rig): idle under 1%, a plate open
  and still under 2%, frame-window redraws while idle at most once a
  minute, nothing at all while locked or with the screens off. Tighten
  as hot spots are fixed.
- For real-hardware profiling, the recipe in
  `claude/memory/profiling-the-shell.md` (perf on one thread, per-thread
  `/proc` stats, commit counts).

## 6. Fast workflows

Agents and the rig are how work gets done; both should be quick.

**Rig tiers**
- *Edit loop* (1 to 2 min): `static` plus the touched check file.
- *Smoke* (under 2 min, new): `tools/rig/run --smoke`, a short list
  beside `ALWAYS` in `changed.py`: `check_load`, `static`, one window,
  one panel, one layer, one restart.
- *Changed* (2 to 6 min): `--changed`, narrowed (below).
- *Full* (the merge gate): one full run per batch of branches, on the
  charger. About 8 min at `-j 4` once the big groups are split; 15 min at
  `-j 2`.
- *CPU* (on demand, `-j 1`): section 5.

**Speed-ups, by gain for the effort**
1. Split `check_windows.py` into three groups (windows, panels, layers),
   and the two big assistant rigs and the default rig the same way; cap a
   group at about 120 s and have `--list` warn above it. This alone
   takes the full suite from about 15 to about 8 min at `-j 4`.
2. Default `-j` follows the charger: `min(4, nproc / 2)` when on mains,
   2 on battery, printed at the start. (The Anker charger drops out under
   heavy rig load; the Lenovo brick doesn't.)
3. A machine-wide rig limit: a lock-file slot count in
   `~/.cache/criticality-rig`, so parallel worktrees can't start more
   rigs than the machine runs well.
4. Shorter picture waits: crop pictures to the plate's own rectangle,
   drop the fixed `sleep(0.6)` in `_same_as`, stop on two still frames,
   and raise `appearance.animationSpeed` in the default rig config.
5. Reuse a rig across groups that differ only in `config`
   (`write_config` with a reset step between them).
6. Narrow `--changed` with an import graph: per component (about 20 of
   39 components have three users or fewer), per `Config` section, per
   singleton member. The full suite stays the merge gate.
7. Faster restarts: poll readiness every 0.1 s; use a reload where a
   check only needs the state files read again.
8. Prune `times.json` of checks that no longer exist.

**Code that agents can work in quickly**
- Split the big files (rule 8). First: `services/Assistant.qml` (the
  1835-line inline `Channel` to `AssistantChannel.qml`, then workflow
  progress and dictation), `AssistantPane.qml` (its inline components and
  the header, conversation, sheets and composer blocks),
  `ContentWindow.qml` (its inline components, the gesture block, the
  plate wiring), `Preview.qml`, and `Config.qml` (a file per section).
  Each split comes with a `check_changed.py` case so the new file picks
  only its checks.
- One formatting commit to make every QML file `qmlformat`-clean, then
  a static check that keeps them clean. That removes the hand-edit list
  and the "diff the HEAD copy first" step.
- A short ownership table (path glob to area) the orchestrator uses so
  two parallel agents never edit the same big file.
- Workflows sized to the work (`claude/memory/fast-workflows.md`): quick
  fixes built inline with a short parallel review; full build, review
  and fix workflows only for large or risky work.

## 7. Roadmap

Each phase ships on its own. Work orders named where they exist; the
rest are to be hung when the phase starts.

**Phase 0: measure and speed up the loop** (about 1 to 2 days)
- The CPU rig (my18nx70x6l5j). Done.
- `-j` by charger (half the processors on the charger, a rig per 2 GB,
  12 at most; 2 on battery), the machine-wide rig slots, `--cpu`
  measuring alone, the smoke tier (about 20 s). Done 2026-12-25: the
  whole suite (705 checks) takes 5:28 at `-j 12` on legion7a (7:40 at 8;
  4:43 at 16, where timing checks begin to fail for the load).
- Split the big rig groups: RIG `split` (check_windows in 4 rigs,
  check_shiftlog in 2). Done; the suite is now bound by its total work.
- The one-time qmlformat commit. Done (70 files; the widgets branch's
  files left out, to be formatted when it merges).

**Phase 1: stop the waste** (a few hours each, measured before and after)
- Gate Pulse and Time on consumers; minute precision when seconds are
  hidden; Radiation and the alarm probes on listeners.
- Countdown bars at 1 to 4 Hz; the tape reels and the core monitor in
  small windows; the plant sample emitting only visible changes.
- Processes on the C++ `ProcMonitor`; NetMon's reader in C++
  (`NetSockets`: sock_diag, no more `ss`, 2026-12-25). Done.

**Phase 2: models in C++** (days each). Done 2026-12-25 (shell
020c0c4), each measured before and after with rig probes:
- The assistant: archives in assistant-archive.json (`save()` 80 ms to
  0.05 ms with 200 archived); the transcript a C++ model (`Transcript`,
  and `MarkdownBlocks` cutting only from the first change) in a ListView
  with reused rows: a tab of 300 rows 727 ms to about 30 ms, a streaming
  step 17.5 ms to about 2 ms, a width change 85 ms to about 2 ms. On
  `--cpu`, assistant_streaming 11.6% to 5.3% of a CPU.
- The shift log cards (`WorkOrderRows`, one ListView): open with 300
  orders 7 to 9 s to 0.1 to 0.2 s, a search keystroke 345 ms to 8 ms.
- The notification history (`NotifHistory`): opening the log with 600
  entries 980M to 42M instructions.
- The launcher (`AppCatalogue`, `LauncherModel`): a keystroke over 1,504
  entries 42 to 62 ms to 1 ms; a scan bringing many entries in, 40 s of
  re-sorting to 0.9 s.
Left for later, only if measured: `save()` still writes each open tab's
rows; stream parsing off the GUI thread; the Channel state machine in
C++.
- The assistant transcript and its archives (my18nwpb8b4wc), after the
  Claude Code tabs (mxzdq32pwhuvm).
- The shift log cards with a filter proxy.
- Then any list that grows: notifications history, launcher results,
  file lists already are (DirModel).

**Phase 3: app processes** (start with an experiment, half a day)
- The grapher as `apps/grapher.qml` in the rig: do `qs.*` and the plugin
  resolve, RSS and start time, IPC by path, Hyprland rules, live
  `shell.json` follow. Done 2026-12-25 (findings in the shell's
  `docs/dev/app-processes.md`): it works with links to the module
  folders; a start of about 0.5 s against 0.14 s in the core (software
  rendering, a busy machine), 130 to 165 MB PSS more than opening it in
  the core; it pulls in all 43 of ShellState's IPC targets and 34 global
  shortcuts, which Hyprland would refuse a second time.
- The start, decided 2026-12-25, in this order, measuring after each:
  1. *Start lean*: the role guard loads only what the app uses (no core
     IPC targets, shortcuts or servers).
  2. *Keep it alive*: closing hides the window; the process quits only
     after a long idle, so only the first open of a session pays the
     start.
  3. *Compile ahead*: QML compiled at build time (qmlcachegen) or the
     disk cache turned back on (nixpkgs turns it off), which speeds the
     core's start too.
  4. *Only if still slow*: start the editor quietly after login (about
     120 MB kept), the editor alone.
  Only the editor and the assistant window move: they gain isolation
  (a crash or stall no longer takes the bar down). Small tools stay in
  the core.
- The role guard and thin `AppWindow`; `Hypr.shellToplevel` across pids;
  the core's supervisor (start on open, hide on close, idle exit,
  restart, rebuild restart).
- Stage 2 done 2026-12-26 (numbers in the shell's
  `docs/dev/app-processes.md` and `docs/dev/native.md`): the role guard,
  the supervisor, keep-alive (`windows.keepAlive`, 60 minutes), and the
  editor as a process of its own behind `editor.ownProcess`, off until
  tried on a real desktop. First open 0.41 to 0.46 s against 0.15 to
  0.25 s in the core, again 0.07 to 0.11 s against 0.12 to 0.36 s; 178 to
  185 MB PSS of its own against 76 to 104 MB in the core, given back when
  it ends. QML compiled ahead takes the core's start from 2.06 to 1.23 s
  (warm, legion7a). So step 4, starting the editor after login, is not
  needed.
- Stage 3, the assistant window, studied 2026-12-26 and not built: the
  window alone in a process of its own protects nothing while the plate
  is out (the plate draws the same pane in the core, which parses the
  stream for both), it would cost about 180 MB, and no crash of the
  assistant's own is known. Instead, in the core: a message sent is never
  lost with the shell or its relay, less parsing, and a log line whenever
  the assistant holds the shell up. If that log, or a crash, shows the
  need: the app owns the sessions, one owner by a lock, window first, the
  plate only after a trial as a layer surface under the frame (Hyprland's
  layer `order` rule can place it).
- New apps can be built as processes of their own from the start.

**Phase 4: the frame window, only where measured** (later)
- Move the plates that the CPU rig shows redrawing the frame window into
  their own surfaces, using the plates registry. Leave the rest.

**Alongside every phase**: split each big file as it is next worked on.

## 8. Risks and open questions

- Two processes writing one state file: StateFile follows outside edits
  and never saves over one it hasn't seen, but two writers can still drop
  a change in a race. Keep one writer per file.
- Layer order across processes can't be controlled: keep every layer
  surface in the core.
- More processes means more memory at peak. Lazy start and idle exit for
  light apps; measure before moving each app.
- The rig runs sway with a software renderer: CPU numbers are higher
  than on the real machine. Compare like with like, and check the GUI
  thread.
- Rebuilds restart the core; app processes need the same treatment or
  they keep running old code from the old store path.
- Open: should the assistant plate (in the frame) and the assistant
  window share one process (the core, driving an app over IPC) or move
  together? Decide during phase 3 with the transcript model in hand.
