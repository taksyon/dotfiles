// nix/nixos/desktop/renewedtab-sync/renewedtab-sync.sys.mjs
/* Two-way sync between the Renewed Tab extension's storage.local and a JSON
 * file in the dotfiles repo (~/.dotfiles/backups/renewedtab/renewedtab.json).
 *
 * Loaded into Firefox's parent process by the autoconfig file (see
 * default.nix). Renewed Tab keeps all of its state in storage.local, which
 * Firefox Sync doesn't carry, so git carries it instead:
 *
 * - Startup: if the file differs from what this profile last synced (a git
 *   pull brought new state, or this profile has never synced), the file
 *   replaces the extension's state and open Renewed Tab pages reload.
 * - While running: every change the extension makes is written back to the
 *   file (debounced), and once more before Firefox quits.
 * - If the file changes on disk while Firefox runs (e.g. `git pull`), it is
 *   left alone: nothing is written over it, and it's loaded at the next
 *   start, replacing whatever was changed in this session.
 *
 * The file uses the format of Renewed Tab's own export (Settings > Import &
 * Export), minus per-machine keys, with sorted keys and indentation so git
 * diffs are readable. It can still be imported by hand.
 *
 * This uses Firefox internals (Management, ExtensionStorageIDB), not a
 * public API, so a Firefox update can break it. Failures are logged to the
 * Browser Console (Ctrl+Shift+J) with the prefix "[renewedtab-sync]" and
 * leave the extension's data untouched.
 *
 * A profile with the pref criticality.linkWindow set is left alone (the
 * shell's link window).
 *
 * RENEWEDTAB_SYNC_FILE overrides the file path (used for testing).
 */

const lazy = {};
ChromeUtils.defineESModuleGetters(lazy, {
  AsyncShutdown: "resource://gre/modules/AsyncShutdown.sys.mjs",
  ExtensionStorageIDB: "resource://gre/modules/ExtensionStorageIDB.sys.mjs",
  Management: "resource://gre/modules/Extension.sys.mjs",
  clearTimeout: "resource://gre/modules/Timer.sys.mjs",
  setTimeout: "resource://gre/modules/Timer.sys.mjs",
});

const ADDON_ID = "{166411f2-402a-4bca-a3da-38b795ec8007}";
// relative to home; the flake sets the pref from settings.json ("dotfiles")
const REPO_FILE = Services.prefs
  .getStringPref("renewedtab-sync.file", ".dotfiles/backups/renewedtab/renewedtab.json")
  .split("/");
// Per profile: the file contents as of the last sync, to tell whether the
// file has changed since.
const STATE_FILE = "renewedtab-sync-last.json";
const DEBOUNCE_MS = 2000;

// Keys that stay on this machine: never written to the file, never replaced
// or deleted by it. Renewed Tab's own export leaves out cache-* and the
// telemetry ids; analytics_reported_date changes daily and would only add
// noise to git.
const LOCAL_KEYS = [
  "analytics_reported_date",
  "posthog_consent",
  "posthog_distinct_id",
  "sentry_opt_out",
];
const isLocalKey = key => key.startsWith("cache-") || LOCAL_KEYS.includes(key);

const log = (...args) => console.log("[renewedtab-sync]", ...args);
const warn = (...args) => console.warn("[renewedtab-sync]", ...args);
const error = (...args) => console.error("[renewedtab-sync]", ...args);

let extension = null; // the running Renewed Tab
let ready = false; // the startup sync is done, so changes may be exported
let pending = false; // a change hasn't been exported yet
let timer = null;
let queue = Promise.resolve(); // runs syncs one at a time

function repoFile() {
  const override = Services.env.get("RENEWEDTAB_SYNC_FILE");
  if (override) {
    return override;
  }
  const home = Services.dirsvc.get("Home", Ci.nsIFile).path;
  return PathUtils.join(home, ...REPO_FILE);
}

function stateFile() {
  return PathUtils.join(PathUtils.profileDir, STATE_FILE);
}

async function readText(path) {
  try {
    return await IOUtils.readUTF8(path);
  } catch (e) {
    if (DOMException.isInstance(e) && e.name == "NotFoundError") {
      return null;
    }
    throw e;
  }
}

function writeText(path, text) {
  return IOUtils.writeUTF8(path, text, { tmpPath: `${path}.tmp` });
}

function serialize(items) {
  const out = {};
  for (const key of Object.keys(items).sort()) {
    if (!isLocalKey(key)) {
      out[key] = items[key];
    }
  }
  return JSON.stringify(out, null, 2) + "\n";
}

function enqueue(task) {
  queue = queue.then(task).catch(e => error(e));
  return queue;
}

async function withDb(ext, fn) {
  const { ExtensionStorageIDB } = lazy;
  // Picks the backend (migrating old JSONFile data if needed), as the
  // storage API does before the extension's first read or write.
  const { backendEnabled } = await ExtensionStorageIDB.selectBackend({
    extension: ext,
  });
  if (!backendEnabled) {
    throw new Error("storage.local isn't on the IndexedDB backend");
  }
  const db = await ExtensionStorageIDB.open(
    ExtensionStorageIDB.getStoragePrincipal(ext),
    ext.hasPermission("unlimitedStorage")
  );
  try {
    return await fn(db);
  } finally {
    db.close();
  }
}

// Writes the extension's state to the file and records it as synced.
async function exportState(db, path) {
  const text = serialize(await db.get(null));
  if (text !== (await readText(path))) {
    await writeText(path, text);
    log(`wrote ${path}`);
  }
  await writeText(stateFile(), text);
}

async function startupSync(ext) {
  const path = repoFile();
  if (!(await IOUtils.exists(PathUtils.parent(path)))) {
    log(`${PathUtils.parent(path)} doesn't exist; not syncing`);
    return;
  }
  const file = await readText(path);
  const last = await readText(stateFile());
  let imported = false;

  await withDb(ext, async db => {
    if (file !== null && file !== last) {
      // Throws on invalid JSON (e.g. merge conflict markers), which leaves
      // syncing off for this session rather than overwrite the file.
      const data = JSON.parse(file);
      const current = await db.get(null);
      const stale = Object.keys(current).filter(
        key => !isLocalKey(key) && !Object.hasOwn(data, key)
      );
      await db.remove(stale);
      await db.set(
        Object.fromEntries(
          Object.entries(data).filter(([key]) => !isLocalKey(key))
        )
      );
      imported = true;
      log(`loaded ${path}`);
    }
    await exportState(db, path);
  });

  ready = true;
  if (imported) {
    reloadPages(ext);
  }
  if (pending) {
    schedule();
  }
}

async function liveSync(ext) {
  pending = false;
  const path = repoFile();
  const file = await readText(path);
  if (file !== null && file !== (await readText(stateFile()))) {
    if (ready) {
      warn(
        `${path} changed outside Firefox; leaving it alone. It will replace ` +
          "Renewed Tab's state at the next Firefox start."
      );
    }
    ready = false;
    return;
  }
  await withDb(ext, db => exportState(db, path));
}

function reloadPages(ext) {
  const base = ext.baseURI.spec;
  for (const win of Services.wm.getEnumerator("navigator:browser")) {
    for (const browser of win.gBrowser?.browsers ?? []) {
      if (browser.currentURI?.spec.startsWith(base)) {
        browser.reload();
      }
    }
  }
}

function schedule() {
  pending = true;
  if (!ready || !extension) {
    return;
  }
  lazy.clearTimeout(timer);
  timer = lazy.setTimeout(() => {
    timer = null;
    const ext = extension;
    enqueue(() => ready && ext && liveSync(ext));
  }, DEBOUNCE_MS);
}

function onChanged(changes) {
  let keys = null;
  try {
    keys = Object.keys(changes);
  } catch {
    // Unknown shape: assume it matters.
  }
  if (keys && keys.length && keys.every(isLocalKey)) {
    return;
  }
  schedule();
}

function onReady(_event, ext) {
  if (ext.id !== ADDON_ID || ext === extension) {
    return;
  }
  extension = ext;
  ready = false;
  enqueue(() => startupSync(ext));
}

function onShutdown(_event, ext) {
  if (ext === extension) {
    extension = null;
    ready = false;
  }
}

async function beforeQuit() {
  if (timer !== null) {
    lazy.clearTimeout(timer);
    timer = null;
    const ext = extension;
    enqueue(() => ready && ext && liveSync(ext));
  }
  await queue;
}

function init() {
  // criticality-shell's link window is a Firefox on a profile of its own,
  // cleared as it closes; its user.js says so. It never syncs, even with
  // Renewed Tab in it: a second Firefox writing the file would stop the main
  // one's sync ("changed outside Firefox").
  if (Services.prefs.getBoolPref("criticality.linkWindow", false)) {
    log("the shell's link window: not syncing");
    return;
  }
  const { Management, ExtensionStorageIDB, AsyncShutdown } = lazy;
  ExtensionStorageIDB.addOnChangedListener(ADDON_ID, onChanged);
  Management.on("ready", onReady);
  Management.on("shutdown", onShutdown);
  AsyncShutdown.profileChangeTeardown.addBlocker(
    "renewedtab-sync: write pending changes",
    beforeQuit
  );
  // In case Renewed Tab started before this ran.
  const ext = WebExtensionPolicy.getByID(ADDON_ID)?.extension;
  if (ext?.state === "Startup: Complete") {
    onReady("ready", ext);
  }
}

// Autoconfig runs while prefs load, before the add-on manager starts
// extensions (at profile-after-change, after plain observers run).
Services.obs.addObserver(function observer() {
  Services.obs.removeObserver(observer, "profile-after-change");
  try {
    init();
  } catch (e) {
    error(e);
  }
}, "profile-after-change");
