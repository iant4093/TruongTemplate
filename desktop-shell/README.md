# Desktop Shell, Security & OS Helpers (Tauri 2)

Reusable cross-platform desktop boilerplate shared across the Tauri apps (`TruongPaper`, `TruongPhoto`, `TruongSync`, `TruongStream`, and `TruongClips`; `TruongFlix` for the updater and power helpers).

## Contents

- [`WindowControls.tsx`](./WindowControls.tsx) — Custom Windows 11 caption buttons (`46×32px` minimize / maximize-restore / `#c42b1c` close-to-tray, with Windows' own Minimize / Maximize / Restore Down / Close tooltips) and shared `is-maximized` / `is-fullscreen` root class watcher (pairs with `styling/codex-dark/theme.css`).
- [`tray_popover.rs`](./tray_popover.rs) — Menu bar / system tray popover from TruongPhoto: lazy window, placed beside the icon on any taskbar edge and monitor, hides on blur (Windows click quirks debounced), closes its WebView after a minute hidden, and on macOS opens over full-screen apps (`CanJoinAllSpaces | FullScreenAuxiliary`, status-bar level).
- [`tauri.conf.template.json`](./tauri.conf.template.json) — Locked-down Tauri 2 config: `withGlobalTauri: false`, strict CSP, ad-hoc macOS signing (`"-"`), scoped `shell.open` regex, and signed GitHub Releases `updater` plugin config.
- [`capabilities.main.template.json`](./capabilities.main.template.json) — Least-privilege Tauri 2 ACL starter: explicit window permissions, `autostart:default`, `dialog:allow-open`, `shell:allow-open`, and explicit per-command allow entries (no raw frontend `updater` or `process` permissions).
- [`ErrorBoundary.tsx`](./ErrorBoundary.tsx) — App-wide crash screen ("Something went wrong", Try Again, Reload) wrapped around `<App />` in `main.tsx`, so a render error never leaves a blank window. Styled only with the shared `--surface-*`, `--border` and `--text-*` variables and `.button` classes.
- [`Dropdown.tsx`](./Dropdown.tsx) + [`escapeStack.ts`](./escapeStack.ts) — The one select menu used by every desktop app: portaled list placed above or below the button, type-to-jump, arrow/Home/End keys, `disabled`, repositioned once per frame while scrolling, Escape closes only the topmost open layer (menus, dialogs), and the menu closes once its button leaves the screen (a shortcut switched the page, or it scrolled away), so it never floats over another page. Use `escapeStack` in your own modals too.
- [`Feedback.tsx`](./Feedback.tsx) + [`feedback.ts`](./feedback.ts) — The one toast, status and confirm system: `notifyInfo` / `notifySuccess` / `notifyError` (or `toast.info` / `.success` / `.error`) with an optional Undo button, a sidebar `<StatusBanner />` that fades on its own, and `await confirmAction(title, label, message?, tone?)` for a red (default) or primary confirm button with focus kept inside the dialog. Mount `<FeedbackHost floatingToasts={false} />` once where the sidebar banner is on screen; leave toasts floating where there is no sidebar. Apps keep them at `src/components/Feedback.tsx` and `src/store/feedback.ts`; set `OFFLINE_TEXT` only in apps that talk to a server. Styles are in `styling/codex-dark/theme.css`.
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

## Mac and Windows parity

Both builds should read like native apps on their own OS:

- Name the OS's own places: "Trash" and "Finder" on macOS, "Recycle Bin" and "File Explorer" on Windows.
- Hide rows and buttons for features one OS doesn't have instead of showing "—" or long "not available" text.
- Give each OS its own shortcuts (Control-Command-F and F11 for full screen; Cmd vs Ctrl).
- List screens, cameras and audio devices with the same friendly names on both ("Screen 1 (Main)"), keeping the OS id underneath.
- If the page handles file drops itself, build the window with `.disable_drag_drop_handler()` so Windows passes the files to the page.
