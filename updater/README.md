# In-App GitHub Releases Self-Updater

Drop-in templates for apps that check GitHub Releases directly and update themselves in place.

## Contents

- [`tauri/updater.rs`](./tauri/updater.rs) — Tauri 2 Rust commands (`check_update_feed`, `install_native_update`) with live byte-progress events, concurrent-install locking, active-job quiesce/cancel before bundle swap, and a macOS Dock-safe `relaunch_after_update` helper (waits for the old PID to exit before running plain `/usr/bin/open` without `-n`, preventing duplicate Dock icons).
- [`tauri/UpdateSettingsCard.tsx`](./tauri/UpdateSettingsCard.tsx) — React settings card (Codex Dark styled) showing current version, GitHub Releases link, release notes, download percentage, and **Download & Install Update**.
- [`tauri/UpdateNotice.tsx`](./tauri/UpdateNotice.tsx) — `useAutoUpdateCheck` + `UpdateNotice`: checks 45 seconds after launch and then twice a day, stops once an update is found, and shows a small "App X is available" notice with **View** (opens Settings) and dismiss. Errors stay quiet; the Settings check shows them. Installing stays the user's choice.
- [`macos-swift/UpdateChecker.swift`](./macos-swift/UpdateChecker.swift) — Native macOS SwiftUI `@Observable` GitHub Releases checker (`releases/latest`, `build-N` tag comparison, ephemeral URLSession, daily auto-check, dismissible banner).
- [`macos-swift/SignedInstall/`](./macos-swift/SignedInstall/) — Signed in-place installer used by TruongCleaner: downloads `SHA256SUMS`, `SHA256SUMS.sig` and the `.zip` only from this repo's release URLs, verifies the Ed25519 signature against the keys in `UpdateTrust.swift` and every file hash, unpacks exactly one `.app`, swaps it in place and cleans up leftovers on the next launch.
- [`macos-swift/release-key.swift`](./macos-swift/release-key.swift) — One-time key tool: `generate` keeps the Ed25519 key in the login Keychain, `public` prints the key for `UpdateTrust.swift`, `setup-ci` stores it as the `UPDATE_SIGNING_KEY` secret so CI signs every release (no manual signing).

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
4. Keep `updater` and `process` permissions **out** of `capabilities/main.json` — all update checks, downloads, and restarts go through the two Rust commands in `updater.rs`. Don't add the JS `@tauri-apps/plugin-updater` / `plugin-process` packages or the Rust `tauri-plugin-process` crate.
5. Download and verify **before** stopping anything: only after the bytes are in hand stop background work (jobs, sidecars, camera sessions, wallpaper hosts), then install and relaunch. A failed download must leave the app running as it was.
6. Render `<UpdateNotice>` once near the root of the main window (hide it while Settings is open), and listen for `desktop-update-progress` in the Settings card for the download bar.
7. Open the window after an update. In `setup`, call `take_post_update_marker(&data_dir)` before deciding whether to start hidden: when it returns true, ignore `--autostart` and run the main window's `unminimize`, `show` and `set_focus`. A normal login start still stays hidden.

## Setup (native macOS Swift)

1. Copy `macos-swift/SignedInstall/` into the app's package and `macos-swift/release-key.swift` into `scripts/`, then replace `{{APP_NAME}}`, `{{BUNDLE_ID}}`, `{{GITHUB_OWNER}}` and `{{REPO_NAME}}`.
2. Run `swift scripts/release-key.swift generate`, paste the output of `swift scripts/release-key.swift public` into `UpdateTrust.productionPublicKeys`.
3. Run `swift scripts/release-key.swift setup-ci` once. From then on `ci-cd/apple-native/ci-macos.yml` signs `SHA256SUMS` on every release from `main`; there is no manual signing step.
