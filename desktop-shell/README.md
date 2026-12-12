# Desktop Shell, Security & OS Helpers (Tauri 2)

Reusable cross-platform desktop boilerplate shared across the Tauri apps (`TruongPaper`, `TruongPhoto`, `TruongSync`, `TruongStream`, and `TruongClips`; `TruongFlix` for the updater and power helpers).

## Contents

- [`WindowControls.tsx`](./WindowControls.tsx) — Custom Windows 11 caption buttons (`46×32px` minimize / maximize-restore / `#c42b1c` close-to-tray) and shared `is-maximized` / `is-fullscreen` root class watcher (pairs with `styling/codex-dark/theme.css`).
- [`tray_popover.rs`](./tray_popover.rs) — Menu bar / system tray popover from TruongPhoto: lazy window, placed beside the icon on any taskbar edge and monitor, hides on blur (Windows click quirks debounced), closes its WebView after a minute hidden, and on macOS opens over full-screen apps (`CanJoinAllSpaces | FullScreenAuxiliary`, status-bar level).
- [`tauri.conf.template.json`](./tauri.conf.template.json) — Locked-down Tauri 2 config: `withGlobalTauri: false`, strict CSP, ad-hoc macOS signing (`"-"`), scoped `shell.open` regex, and signed GitHub Releases `updater` plugin config.
- [`capabilities.main.template.json`](./capabilities.main.template.json) — Least-privilege Tauri 2 ACL starter: explicit window permissions, `autostart:default`, `dialog:allow-open`, `shell:allow-open`, and explicit per-command allow entries (no raw frontend `updater` or `process` permissions).
- [`ErrorBoundary.tsx`](./ErrorBoundary.tsx) — App-wide crash screen ("Something went wrong", Try Again, Reload) wrapped around `<App />` in `main.tsx`, so a render error never leaves a blank window. Styled only with the shared `--surface-*`, `--border` and `--text-*` variables and `.button` classes.
- [`Dropdown.tsx`](./Dropdown.tsx) + [`escapeStack.ts`](./escapeStack.ts) — The one select menu used by every desktop app: portaled list placed above or below the button, type-to-jump, arrow/Home/End keys, `disabled`, repositioned once per frame while scrolling, and Escape closes only the topmost open layer (menus, dialogs). Use `escapeStack` in your own modals too.
- [`power.rs`](./power.rs) — Thread-safe RAII `SleepGuard` (macOS `/usr/bin/caffeinate -i -w <pid>`, Windows `PowerCreateRequest` / `PowerSetRequest` handle — safe across Tokio blocking threads) plus `is_on_battery()` (`pmset -g batt` / `GetSystemPowerStatus`).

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
