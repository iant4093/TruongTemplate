# Desktop Shell, Security & OS Helpers (Tauri 2)

Reusable cross-platform desktop boilerplate shared across the Tauri apps (`TruongPaper`, `TruongPhoto`, `TruongSync`, `TruongStream`, and `TruongClips`; `TruongFlix` for the updater and power helpers).

## Contents

- [`WindowControls.tsx`](./WindowControls.tsx) — Custom Windows 11 caption buttons (`46px` wide and the full height of the title bar, like TruongStream's: minimize / maximize-restore / `#c42b1c` close-to-tray, with Windows' own Minimize / Maximize / Restore Down / Close tooltips) and shared `is-maximized` / `is-fullscreen` root class watcher (pairs with `styling/codex-dark/theme.css`).
- [`tray_popover.rs`](./tray_popover.rs) — Menu bar / system tray popover from TruongPhoto: lazy window, placed beside the icon on any taskbar edge and monitor, hides on blur (Windows click quirks debounced), closes its WebView after a minute hidden, and on macOS opens over full-screen apps on any Space: it becomes a non-activating panel (`CanJoinAllSpaces | FullScreenAuxiliary`, status-bar level) and is shown without activating the app, because activating the app makes macOS switch to the desktop Space.
- [`mini-view/`](./mini-view) — The mini view every tray app shows from its menu bar / tray icon, in the `tray_popover.rs` window: `MiniView` frame (icon, name, status badge, a scrolling body whose scroll bar never touches text or the card edge, the app's own buttons, then Open and Quit), `MiniRow` (always one line; what is cut short shows on hover) / `MiniNote` / `MiniActions`, and `useMiniViewVisibility` so live updates run only while it is on screen. `tray.html` and `tray-main.tsx` are the popover's own page. Styles are the `.mini-view*` rules in `styling/codex-dark/theme.css`.
- [`installer/`](./installer) — The branded Windows installer every app ships: `installer.nsh` (dark welcome, finish and header in the apps' colors, icon on the right of the header) and `make-installer-art.py`, which draws each app's `sidebar.bmp` and `header.bmp` from its name, tagline and icon.
- [`uninstall.rs`](./uninstall.rs) — Clean uninstall: `--uninstall-cleanup` / `--delete-data` handling for `main.rs`, and helpers to remove login items, Run values, LaunchAgents, saved sign-ins and data folders while keeping the user's own files. The uninstaller and TruongLauncher run it; see [Uninstall and app data](#uninstall-and-app-data).
- [`tauri.conf.template.json`](./tauri.conf.template.json) — Locked-down Tauri 2 config: `withGlobalTauri: false`, strict CSP, ad-hoc macOS signing (`"-"`), scoped `shell.open` regex, and signed GitHub Releases `updater` plugin config.
- [`capabilities.main.template.json`](./capabilities.main.template.json) — Least-privilege Tauri 2 ACL starter: explicit window permissions, `autostart:default`, `dialog:allow-open`, `shell:allow-open`, and explicit per-command allow entries (no raw frontend `updater` or `process` permissions).
- [`appShell.ts`](./appShell.ts) — `installAppShell({ appName, main })` once per window: spellcheck off in every text box, no accidental drags of icons, pictures and links, F5 / Ctrl+R / the web view's find bar turned off, Ctrl+Q to quit on Windows (`quit.rs`), and uncaught errors sent to `error_log.rs`. In the main window also Ctrl/Cmd+1–9 for the sidebar pages, Ctrl/Cmd+F or `/` for the page's `input[type="search"]`, Ctrl/Cmd+W like the close button, and the window title following the open page ("TruongSync · Activity"). The main capability needs `core:window:allow-close` and `core:window:allow-set-title`.
- [`about.rs`](./about.rs) + [`AboutCard.tsx`](./AboutCard.tsx) + [`clipboard.ts`](./clipboard.ts) — Settings › About (version, system, the `data_home.rs` folder, Open data folder, Copy details with the latest errors) and the commands behind `updater/tauri/WhatsNewNotice.tsx` ("Updated to vX" once after each update, with the release notes a click away). Register `about_info`, `open_data_folder`, `open_release_notes` and `take_version_change`.
- [`blockPrint.ts`](./blockPrint.ts) — Turns off the web view's print dialog (Ctrl+P / Cmd+P). Import it at the top of every page's entry file (`main.tsx`, `tray-main.tsx`).
- [`main_window.rs`](./main_window.rs) — The standard plugins (one running copy first, shell, dialog, start at login with `--autostart`, updater, window size memory) and the main window: dark, 51px app-drawn title bar, Mac traffic lights at (20, 22), no system frame on Windows, close hides to the tray (leaving full screen first on Mac) and sends `main-window-hidden`, which pages listen for to pause video, since a hidden window on Windows still reports itself visible, and the right way to open after a login start or an update (`open_on_start`).
- [`tray.rs`](./tray.rs) — The menu bar / tray icon: left click opens the mini view, right click shows Open, the app's own items and Quit (through `quit.rs`). `set_items` / `set_tooltip` refresh it only when something changed. Needs tauri 2.13.1 or newer (`icon_templated`).
- [`command_check.rs`](./command_check.rs) — A test that every command is in `generate_handler!`, `build.rs`'s `APP_COMMANDS` and some window's capability, so a missing one fails in CI instead of silently in the app.
- [`Sidebar.tsx`](./Sidebar.tsx) + [`ui.tsx`](./ui.tsx) — The shared sidebar (name and icon, pages with counts, status banner, status card, Settings) and page building blocks: `ViewHeader`, `SectionTitle`, `Badge` (only problems get a color), `ToggleRow`, `SegmentedControl`, `EmptyState`.
- [`ContextMenu.tsx`](./ContextMenu.tsx) — The app's own right-click menu: Cut, Copy, Paste, Select all in text fields, Copy on selected text, then the app's items. Without it `appShell.ts` still blocks the web view's menu outside text fields. Escape and the arrow keys stay with the menu (it is the top `escapeStack` layer while open). Apps with their own stylesheet need the `.context-menu*`, `.row-between` and `.muted` rules from `styling/codex-dark/theme.css` for this and `UpdateSettingsCard`.
- [`testing/tauriMock.ts`](./testing/tauriMock.ts) — `mockCommands({...})` for front-end tests: answers `invoke` from a table (shared commands answered like a fresh install), records the calls and fails clearly on a command with no answer.
- [`format.ts`](./format.ts) — One way to show sizes (`formatBytes`), lengths of time (`formatDuration`, `formatClock`), how long ago (`formatRelativeTime`), dates and counts (`plural`), so every app words them the same. `testing/format.test.ts` checks them.
- [`data_home.rs`](./data_home.rs) — The app's one data folder, `TruongX` in Application Support (Mac) or `%LOCALAPPDATA%` (Windows), with `settings.json`, `data/`, `cache/` and `logs/`, and the one-time move from older layouts (big folders renamed in place, small files copied, compared and kept 30 days in `backups/before-move/`, everything undone if a step fails). See [Data folder](#data-folder).
- [`settings_file.rs`](./settings_file.rs) + [`appSettings.ts`](./appSettings.ts) — `settings.json`: the theme (`get_theme` / `set_theme`, replacing the old `theme.rs` and `theme.txt`), the last page, the last version and small choices that used to live in the web view's storage. Read once before the first paint, saved with a temporary file and a rename.
- [`lastPage.ts`](./lastPage.ts) — Reopens the app on the page it was closed on: `initialPage(pages, fallback, isAvailable?)` for the store's first value and `rememberPage(page)` when the page changes. Never reopens Settings, falls back to the first page when the page is gone, and forgets the page if it crashed.
- [`error_log.rs`](./error_log.rs) — `logs/errors.log`: errors and panics only, plus front-end crashes (`appShell.ts`, `ErrorBoundary.tsx`). Capped at about 1 MB (512 KB, then `errors.old.log`), 120 lines a minute, with sign-in values, web address queries, email addresses, the home folder and user name removed. About's "Copy details" adds the latest errors.
- [`quit.rs`](./quit.rs) — One quit path for Cmd+Q, Ctrl+Q (Windows), the tray menu and the mini view: quits at once when nothing is running, otherwise asks "X is running. Quit anyway?" (Keep running is the default). Restarts and shutdowns never go through it.
- [`ErrorBoundary.tsx`](./ErrorBoundary.tsx) — App-wide crash screen ("Something went wrong", Try Again, Reload, Copy error) wrapped around `<App />` in `main.tsx`, so a render error never leaves a blank window. Styled only with the shared `--surface-*`, `--border` and `--text-*` variables and `.button` classes.
- [`Dropdown.tsx`](./Dropdown.tsx) + [`escapeStack.ts`](./escapeStack.ts) — The one select menu used by every desktop app: portaled list placed above or below the button, type-to-jump, arrow/Home/End keys, `disabled`, repositioned once per frame while scrolling, Escape closes only the topmost open layer (menus, dialogs), and the menu closes once its button leaves the screen (a shortcut switched the page, or it scrolled away), so it never floats over another page. Use `escapeStack` in your own modals too.
- [`Feedback.tsx`](./Feedback.tsx) + [`feedback.ts`](./feedback.ts) — The one toast, status and confirm system: `notifyInfo` / `notifySuccess` / `notifyError` (or `toast.info` / `.success` / `.error`) with an optional Undo button and a Copy button on errors, a sidebar `<StatusBanner />` that fades on its own, and `await confirmAction(title, label, message?, tone?)` for a red (default) or primary confirm button with focus kept inside the dialog. Mount `<FeedbackHost floatingToasts={false} />` once where the sidebar banner is on screen; leave toasts floating where there is no sidebar. Apps keep them at `src/components/Feedback.tsx` and `src/store/feedback.ts`; set `OFFLINE_TEXT` only in apps that talk to a server. Styles are in `styling/codex-dark/theme.css`.
- [`motion.ts`](./motion.ts) + [`Skeleton.tsx`](./Skeleton.tsx) — Shared motion with `styling/codex-dark/motion.css`: call `installMotion()` once per window (pauses loops while hidden, replays the mini view entrance, fades images in, glides segmented-control highlights), `useLeaving()` to fade out removed rows and messages, `useDoneFlash()` for "Copied" / "Saved", and `<SkeletonList />` while a list loads. Opacity and transform only; reduced motion turns it off.
- [`power.rs`](./power.rs) — Thread-safe RAII `SleepGuard` (macOS `/usr/bin/caffeinate -i -w <pid>`, Windows `PowerCreateRequest` / `PowerSetRequest` handle — safe across Tokio blocking threads) plus `is_on_battery()` (`pmset -g batt` / `GetSystemPowerStatus`; desktops and VMs that report no battery never count as on battery).
- [`process.rs`](./process.rs) — Helper tools and file writes: `assign_to_kill_on_close_job` (Windows ends ffmpeg, rclone and other helpers when the app quits or crashes; `assign_handle_to_kill_on_close_job` for a tokio child), `background_priority()` / `helper_creation_flags()` so long jobs give way to games, `fullscreen_app_running()` to hold off heavy work while a game or presentation has the screen, `run_command_with_timeout` (kills a stuck tool, caps its output) and `atomic_write_bytes` (no half-written files after a crash, retries renames that antivirus blocks). Every app that starts a helper tool assigns it to the job right after `spawn()`.

## One running copy

Register `tauri_plugin_single_instance` as the **first** plugin so a second launch (Dock, Start menu, login item, file open) focuses the open window and exits before it touches the app's data, ports, cameras or sidecars:

```rust
.plugin(tauri_plugin_single_instance::init(|app, _args, _cwd| {
    if let Some(window) = app.get_webview_window("main") {
        let _ = window.show();
        let _ = window.unminimize();
        let _ = window.set_focus();
    }
}))
```

Create heavy app state inside `.setup()` (`app.manage(...)`), not before the builder, so the second copy never opens GPU, device or database handles.

## Right-click menu

The web view has its own right-click menu (Reload, Back, Print, and Inspect on Windows). Replace it with the app's own menu, or at least block it outside text boxes in `main.tsx`, so a stray Reload never drops the user's work:

```ts
document.addEventListener('contextmenu', (event) => {
  const target = event.target instanceof Element ? event.target : null;
  if (target?.closest('input, textarea, [contenteditable="true"]')) return;
  event.preventDefault();
});
```

## Window buttons

Every desktop app draws its own title bar, 51px tall, and places the window buttons the same way:

- **Mac:** native buttons over the title bar, set when the main window is built:

  ```rust
  #[cfg(target_os = "macos")]
  let builder = builder
      .title_bar_style(tauri::TitleBarStyle::Overlay)
      .hidden_title(true)
      .traffic_light_position(tauri::LogicalPosition::new(20.0, 22.0));
  ```

- **Windows:** `decorations(false)` and `<WindowsCaptionButtons />` as the last item of the title bar. The buttons fill the title bar from top to bottom (`.caption-buttons { align-self: stretch }`), 46px wide each.

## Sidebar layout

Every desktop app with a sidebar ends it the same way, top to bottom: the app's own nav items, a `.sidebar-spacer`, the `<StatusBanner />`, one status tile, then Settings as the last item at the bottom left. Settings never sits in the middle of the list.

The status tile is a `<button className="sidebar-resources">` (add `is-active` while its panel or view is open) holding two or three `.resource-row` lines, such as a connection dot and a count. It uses the outlined, rounded tile from `styling/codex-dark/theme.css`; don't restyle it per app.

## Settings shortcut

Every app opens Settings with Command+comma on a Mac and Ctrl+comma on Windows. Add this in `App.tsx`, with the app's own way of showing Settings:

```ts
useEffect(() => {
  const onKey = (e: KeyboardEvent) => {
    if (e.key !== ',' || e.repeat || e.altKey || e.shiftKey || !(e.metaKey || e.ctrlKey)) return;
    e.preventDefault();
    openSettings();
  };
  window.addEventListener('keydown', onKey);
  return () => window.removeEventListener('keydown', onKey);
}, [openSettings]);
```

## Remember window size

Every app reopens its main window where it was left, at the same size and maximized if it was. Add `tauri-plugin-window-state` and register it after the updater:

```rust
/// What the main window keeps between launches: size, position and maximized.
pub(crate) const WINDOW_STATE: tauri_plugin_window_state::StateFlags =
    tauri_plugin_window_state::StateFlags::SIZE
        .union(tauri_plugin_window_state::StateFlags::POSITION)
        .union(tauri_plugin_window_state::StateFlags::MAXIMIZED);

.plugin(
    tauri_plugin_window_state::Builder::default()
        .with_state_flags(WINDOW_STATE)
        .with_filter(|label| label == "main")
        .build(),
)
```

- Keep `VISIBLE` out of the flags, so a launch at login still starts hidden in the tray.
- Add `FULLSCREEN` only in apps whose window is always shown at launch (TruongClips, TruongStream): turning on full screen for a hidden window misbehaves on macOS.
- Apps that hide to the tray on close should also save in their close handler, because an update or a shutdown can end the app without an exit event:

```rust
if !window.is_fullscreen().unwrap_or(false) {
    let _ = tauri_plugin_window_state::AppHandleExt::save_window_state(window.app_handle(), WINDOW_STATE);
}
```

- Pin the plugin to a version whose `tauri` requirement matches the app's lockfile, so adding it doesn't upgrade Tauri.

## Release build settings

Put this in the workspace `Cargo.toml` so installers are small and fast. Keep `panic = "unwind"` only if the app catches panics (`catch_unwind`) to keep running; otherwise use `"abort"`.

```toml
[profile.release]
codegen-units = 1
lto = "thin"
opt-level = 3
panic = "abort"
strip = true

# Proc-macros are dlopen'ed at compile time; stripping them breaks loading on macOS.
[profile.release.build-override]
strip = false
```

## Plain screens

Every screen shows only what is needed to use it, in as few words as possible:

- Page headers have a title and, at most, a count or a time (`Checked 2 min ago`), never a sentence about the page.
- A setting's label says what it does. Add a description only when the label can't, and keep it under ten words.
- Empty states have a short title and the one button that fixes them.
- Only problems get a color. Good states (`Ready`, `Up to date`, `Connected`) use the plain `.badge` look; `.badge-ok` and `.ok-banner` are quiet on purpose. Warnings and errors keep `.badge-warn` and `.badge-danger`.
- Tool names, versions and how a feature works belong in the README, not on screen.

## Mac and Windows parity

Both builds should read like native apps on their own OS:

- Name the OS's own places: "Trash" and "Finder" on macOS, "Recycle Bin" and "File Explorer" on Windows.
- Hide rows and buttons for features one OS doesn't have instead of showing "—" or long "not available" text.
- Give each OS its own shortcuts (Control-Command-F and F11 for full screen; Cmd vs Ctrl).
- List screens, cameras and audio devices with the same friendly names on both ("Screen 1 (Main)"), keeping the OS id underneath.
- If the page handles file drops itself, build the window with `.disable_drag_drop_handler()` so Windows passes the files to the page.

## Mini view from the tray icon

Every desktop app with a menu bar / tray icon opens a small mini view on a left click and keeps its menu on a right click. Only the rows and buttons inside differ per app.

1. Copy `tray_popover.rs` into `src-tauri/src/`, set `{{APP_NAME}}`, `POPOVER_URL` to `tray.html`, and the height to fit the content without scrolling.
2. In the tray builder: `.show_menu_on_left_click(false)` and, in `on_tray_icon_event`, call `tray_popover::toggle_tray_popover(app, rect)` on a left-button `Up` click.
3. Copy `mini-view/tray.html` to the app root, `tray-main.tsx` and `MiniView.tsx` to `src/tray/`, and write `src/tray/TrayApp.tsx` with `<MiniView>`. Add the page to Vite: `build.rollupOptions.input = { main: resolve(__dirname, 'index.html'), tray: resolve(__dirname, 'tray.html') }`.
4. Add `src-tauri/capabilities/tray.json` for the popover window only:

```json
{
  "identifier": "tray",
  "windows": ["tray-popover"],
  "permissions": [
    "core:default",
    "core:window:allow-hide",
    "core:window:allow-show",
    "core:window:allow-set-focus",
    "allow-show-main-window",
    "allow-quit-app"
  ]
}
```

5. macOS needs `"macOSPrivateApi": true` (transparent window) and `objc2` / `objc2-app-kit` (feature `NSWindow`) so it opens over full-screen apps.

Load data in `useMiniViewVisibility`'s show callback and listen to the app's own events only while shown; never poll while hidden.

## Windows installer

Every Windows app ships the same dark, branded installer instead of Tauri's plain default: its icon, name and tagline on the welcome and finish pages, its icon in the header of the other pages and the uninstaller. Only the look changes. Install, upgrade in place, auto-update and uninstall run as before, because Tauri still builds the installer and the updater's passive mode skips these pages.

1. Copy `installer/installer.nsh` to `src-tauri/installer/`.
2. From the repo root, draw the art: `python3 path/to/TruongTemplate/desktop-shell/installer/make-installer-art.py src-tauri` (needs Pillow; add `--tagline` if `bundle.shortDescription` is too long). Commit `src-tauri/installer/sidebar.bmp` and `header.bmp`; CI doesn't run the script.
3. Point the bundle at them, as in `tauri.conf.template.json`:

```json
"windows": {
  "nsis": {
    "installerIcon": "icons/icon.ico",
    "headerImage": "installer/header.bmp",
    "sidebarImage": "installer/sidebar.bmp",
    "uninstallerHeaderImage": "installer/header.bmp",
    "installerHooks": "installer/installer.nsh"
  }
}
```

Run the script again after changing the app's icon or tagline. Keep `installMode` and the updater's `windows.installMode` as they are; changing either changes where the app installs and how updates run.

## Data folder

Every app keeps what it owns in one folder named after its product name, laid out the same way:

| | Mac | Windows |
|---|---|---|
| Folder | `~/Library/Application Support/TruongX` | `%LOCALAPPDATA%\TruongX` |
| `settings.json` | theme, last page, last version, small choices | same |
| `data/` | databases, libraries, sign-ins | same |
| `cache/` | thumbnails, previews, buffers: anything that rebuilds | same |
| `logs/errors.log` | errors only, about 1 MB at most | same |

The user's own files (clips, exports, synced folders) stay where they chose. Options an app already keeps in its database stay there. On Windows the per-user installer also puts the app itself in `%LOCALAPPDATA%\TruongX`, so uninstall code removes only the entries `data_home::APP_DATA_ENTRIES` lists (`home.remove_app_data`), never the folder. The web view's storage and the window-state plugin's file stay in Tauri's identifier folders.

Wiring, in `setup` before any database opens or helper starts:

```rust
let home = data_home::Home::for_app("TruongX");
let outcome = data_home::migrate(&home, &[ /* the old layout, item by item */ ]);
home.ensure_dirs()?;
data_home::prune_backups(&home);
let log = error_log::ErrorLog::open(home.logs());
error_log::install_panic_hook(log.clone());
if let Some(err) = &outcome.error { log.write("data_home", err); }
let settings = settings_file::Settings::load(home.settings_file());
settings_file::import_theme_txt(&settings, app.handle());
app.manage(settings);
app.manage(log);
app.manage(data_home::DataFolder(home.root.clone()));
// The auto-update switch lives at TruongX/auto_update.json; TruongLauncher edits it there.
let auto_updater = auto_update::AutoUpdater::load(&home.root);
app.manage(Arc::new(quit::QuitGuard::new(|app| app.exit(0)).busy_when(/* the updater's busy check */)));
#[cfg(target_os = "macos")]
quit::install_mac_menu(app.handle())?;
```

and in `main.tsx`, `await loadAppSettings()` before rendering. Register `settings_all`, `settings_set`, `get_theme`, `set_theme`, `log_error`, `recent_errors` and `request_quit`. Before an app ships its move, TruongLauncher's catalog must list both the old and new folders, since it edits other apps' settings and deletes their data on uninstall.

## Uninstall and app data

Uninstalling an app leaves nothing running and nothing registered, keeps the user's settings and library unless they ask to delete them, and never touches their own files.

- **Kept by default:** settings, the library database, sign-ins, and data that takes long to rebuild (thumbnails, face and search data, downloaded models), so a reinstall picks up where it left off.
- **Deleted on request:** Windows' uninstaller has a "Delete app data" checkbox (Tauri's own, unchecked by default). On Mac, apps go to the Trash by hand, so TruongLauncher's uninstall with "Also delete data" is the full clean-up. Either one removes everything the app created.
- **Always removed:** anything that keeps running or registers itself: login items, helpers and daemons, LaunchAgents, AutoPlay or file handlers, drivers, scheduled tasks.
- **Always cleared:** logs and temporary caches (WebView caches, video transcodes, a replay buffer), since they rebuild by themselves and only take up space. `clear_rebuildable` handles the WebView and Mac `Caches` / `Logs` folders; `run()` adds the app's own.
- **Never deleted:** the user's own files, such as photos, clips, exports and synced folders, even with "Delete app data". If one of them lives inside the data folder (phone uploads), keep that folder.

How it works:

1. Copy `uninstall.rs` to `src-tauri/src/`, add `mod uninstall;` to `main.rs` and call it before anything else, so no window, tray icon or single-instance hand-off starts:

```rust
fn main() {
    if let Some(cleanup) = uninstall::requested() {
        uninstall::run(cleanup);
        return;
    }
    app_lib::run();
}
```

2. Fill in `run()`: undo every registration the app makes (start from the code that turns each one on, and call its "off" path), clear the `data_home.rs` folder's `cache/` and `logs/`, and under `delete_data` call `home.remove_app_data(&[folders of the user's own files])` (never delete that folder as a whole: on Windows it is also the per-user install folder) and remove any data the app keeps outside the folders named after its identifier, with `remove_dir_keeping` for folders that hold the user's files. The identifier folders (`%APPDATA%` / `%LOCALAPPDATA%\<identifier>`, `~/Library/Application Support/<identifier>`, Caches, WebKit, Preferences) are removed by the uninstaller and the launcher, so `run()` doesn't need to. Every step is best effort; never fail or show UI.
3. `installer/installer.nsh` already runs the app with `--uninstall-cleanup` (plus `--delete-data` when the box is ticked) before the files go, removes the login item's Task Manager entry, and skips both during auto-updates. `/DELETEAPPDATA` ticks the box for a silent uninstall.
4. Add the marker to `src-tauri/Info.plist` (create it with just this key if the app has none), so TruongLauncher knows the Mac app understands the flag; older builds would open a window instead:

```xml
<key>TruongUninstallCleanup</key>
<true/>
```

5. Add the `data_home.rs` folder (and any older one an update may not have moved yet) to the app's `extra_data` in TruongLauncher's catalog, with the folders to keep.

