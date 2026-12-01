# In-App GitHub Releases Self-Updater

Drop-in templates for apps that check GitHub Releases directly and update themselves in place.

## Contents

- [`tauri/updater.rs`](./tauri/updater.rs) — Tauri 2 Rust commands (`check_update_feed`, `install_native_update`) with live byte-progress events, concurrent-install locking, active-job quiesce/cancel before bundle swap, and a macOS Dock-safe `relaunch_after_update` helper (waits for the old PID to exit before running plain `/usr/bin/open` without `-n`, preventing duplicate Dock icons).
- [`tauri/UpdateSettingsCard.tsx`](./tauri/UpdateSettingsCard.tsx) — React settings card (Codex Dark styled) showing current version, GitHub Releases link, release notes, download percentage, and **Download & Install Update**.
- [`macos-swift/UpdateChecker.swift`](./macos-swift/UpdateChecker.swift) — Native macOS SwiftUI `@Observable` GitHub Releases checker (`releases/latest`, `build-N` tag comparison, ephemeral URLSession, daily auto-check, dismissible banner).

## Setup (Tauri 2)

1. Generate a signing key pair once per app:
   ```bash
   npx tauri signer generate -w ~/.tauri/{{APP_SLUG}}.key
   ```
2. Put the **public** key string into `src-tauri/tauri.conf.json` under `plugins.updater.pubkey`, and point `endpoints` to:
   ```text
   https://github.com/{{GITHUB_OWNER}}/{{REPO_NAME}}/releases/latest/download/latest.json
   ```
3. Store the **private** key file contents in GitHub Actions secret `TAURI_SIGNING_PRIVATE_KEY` (used by `ci-cd/tauri-desktop/ci.yml`).
4. Keep `updater` and `process` permissions **out** of `capabilities/main.json` — all update checks, downloads, and restarts go through the two Rust commands in `updater.rs`.
