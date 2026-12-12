# Desktop Shell, Security & OS Helpers (Tauri 2)

Reusable cross-platform desktop boilerplate shared across the Tauri apps (`TruongPaper`, `TruongPhoto`, `TruongSync`, `TruongStream`, and `TruongClips`; `TruongFlix` for the updater and power helpers).

## Contents

- [`WindowControls.tsx`](./WindowControls.tsx) — Custom Windows 11 caption buttons (`46×32px` minimize / maximize-restore / `#c42b1c` close-to-tray) and shared `is-maximized` / `is-fullscreen` root class watcher (pairs with `styling/codex-dark/theme.css`).
- [`tauri.conf.template.json`](./tauri.conf.template.json) — Locked-down Tauri 2 config: `withGlobalTauri: false`, strict CSP, ad-hoc macOS signing (`"-"`), scoped `shell.open` regex, and signed GitHub Releases `updater` plugin config.
- [`capabilities.main.template.json`](./capabilities.main.template.json) — Least-privilege Tauri 2 ACL starter: explicit window permissions, `autostart:default`, `dialog:allow-open`, `shell:allow-open`, and explicit per-command allow entries (no raw frontend `updater` or `process` permissions).
- [`power.rs`](./power.rs) — Thread-safe RAII `SleepGuard` (macOS `/usr/bin/caffeinate -i -w <pid>`, Windows `PowerCreateRequest` / `PowerSetRequest` handle — safe across Tokio blocking threads) plus `is_on_battery()` (`pmset -g batt` / `GetSystemPowerStatus`).
