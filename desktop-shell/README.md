# Desktop Shell, Security & OS Helpers (Tauri 2)

Reusable cross-platform desktop boilerplate shared across the Tauri apps (`TruongPaper`, `TruongPhoto`, `TruongSync`, `TruongStream`, and `TruongClips`; `TruongFlix` for the updater and power helpers).

## Contents

- [`WindowControls.tsx`](./WindowControls.tsx) — Custom Windows 11 caption buttons (`46×32px` minimize / maximize-restore / `#c42b1c` close-to-tray) and shared `is-maximized` / `is-fullscreen` root class watcher (pairs with `styling/codex-dark/theme.css`).
- [`tray_popover.rs`](./tray_popover.rs) — Menu bar / system tray popover from TruongPhoto: lazy window, placed beside the icon on any taskbar edge and monitor, hides on blur (Windows click quirks debounced), closes its WebView after a minute hidden, and on macOS opens over full-screen apps (`CanJoinAllSpaces | FullScreenAuxiliary`, status-bar level).
- [`tauri.conf.template.json`](./tauri.conf.template.json) — Locked-down Tauri 2 config: `withGlobalTauri: false`, strict CSP, ad-hoc macOS signing (`"-"`), scoped `shell.open` regex, and signed GitHub Releases `updater` plugin config.
- [`capabilities.main.template.json`](./capabilities.main.template.json) — Least-privilege Tauri 2 ACL starter: explicit window permissions, `autostart:default`, `dialog:allow-open`, `shell:allow-open`, and explicit per-command allow entries (no raw frontend `updater` or `process` permissions).
- [`power.rs`](./power.rs) — Thread-safe RAII `SleepGuard` (macOS `/usr/bin/caffeinate -i -w <pid>`, Windows `PowerCreateRequest` / `PowerSetRequest` handle — safe across Tokio blocking threads) plus `is_on_battery()` (`pmset -g batt` / `GetSystemPowerStatus`).

## Mac and Windows parity

Both builds should read like native apps on their own OS:

- Name the OS's own places: "Trash" and "Finder" on macOS, "Recycle Bin" and "File Explorer" on Windows.
- Hide rows and buttons for features one OS doesn't have instead of showing "—" or long "not available" text.
- Give each OS its own shortcuts (Control-Command-F and F11 for full screen; Cmd vs Ctrl).
- List screens, cameras and audio devices with the same friendly names on both ("Screen 1 (Main)"), keeping the OS id underneath.
- If the page handles file drops itself, build the window with `.disable_drag_drop_handler()` so Windows passes the files to the page.
