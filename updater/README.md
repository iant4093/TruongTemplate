# In-App GitHub Releases Self-Updater

Drop-in templates for apps that check GitHub Releases directly and update themselves in place.

## Contents

- [`tauri/updater.rs`](./tauri/updater.rs) — Tauri 2 Rust commands (`check_update_feed`, `install_native_update`) with live byte-progress events, concurrent-install locking, active-job quiesce/cancel before bundle swap, and a macOS Dock-safe `relaunch_after_update` helper (waits for the old PID to exit before running plain `/usr/bin/open` without `-n`, preventing duplicate Dock icons).
- [`tauri/auto_update.rs`](./tauri/auto_update.rs) — Optional. The **Install updates automatically** setting (off by default, saved in `auto_update.json`): a timer-only schedule (by default the first check 3 minutes after launch, then every 6 hours) that installs only at a quiet moment — the app's own busy check passes, the window reports nothing running, nobody has touched the keyboard or mouse for 10 minutes by default (macOS and Windows), and no full-screen game or presentation is running (Windows). A failed version waits 6 hours, also across a restart. Commands: `get_auto_update`, `set_auto_update`, `set_auto_update_busy`; status goes out as `auto-update-status`.
- [`tauri/autoUpdate.ts`](./tauri/autoUpdate.ts) — `useAutoUpdate` (the toggle and its status line), `useAutoUpdateBusy` (tell the app an edit or upload is running in the window) and the shared wording. Does nothing outside the desktop app, so browser previews and tests need no mock.
- [`tauri/UpdateSettingsCard.tsx`](./tauri/UpdateSettingsCard.tsx) — React settings card (Codex Dark styled) showing current version, GitHub Releases link, release notes, download percentage, **Download & Install Update**, and the automatic-update toggle when passed `autoUpdate`.
- [`tauri/UpdateNotice.tsx`](./tauri/UpdateNotice.tsx) — `useAutoUpdateCheck` + `UpdateNotice`: checks 45 seconds after launch and then twice a day, stops once an update is found, and shows a small "App X is available" notice with **View** (opens Settings) and dismiss. Errors stay quiet; the Settings check shows them. Installing stays the user's choice.
- [`tauri/WhatsNewNotice.tsx`](./tauri/WhatsNewNotice.tsx) — "Updated to App vX" once after each update (the version is kept in a file by `desktop-shell/about.rs`, so it survives updates), with **What's new** opening that version's release notes. Mount it once in the main window.
- [`macos-swift/UpdateChecker.swift`](./macos-swift/UpdateChecker.swift) — Native macOS `@Observable` checker and installer from TruongCleaner: reads recent GitHub releases, skips builds that aren't signed yet, installs through `SignedInstall/`, waits while the app's `isBusy` work runs, the optional **Install updates automatically** setting (quiet for 10 minutes, retries a failed build after 6 hours) and reopens the app after the update.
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
6. Render `<UpdateNotice>` once near the root of the main window (hide it while Settings is open), and put `<UpdateSettingsCard>` in every app's Settings under **Updates** (it listens for `desktop-update-progress` for the download bar), so the update section looks and works the same everywhere.
7. Open the window after an update. Every app uses this one `updater.rs` (no separate `post_update.rs`), with the `data_home.rs` folder as its data dir, so the marker is `TruongX/post_update_relaunch`. In `setup`, call `take_post_update_marker(&home.root)` before deciding whether to start hidden; `desktop-shell/main_window.rs`'s `open_on_start` does the rest. `Some(Relaunch::Open)` (the user pressed Install): ignore `--autostart` and run the main window's `unminimize`, `show` and `set_focus`. `Some(Relaunch::Background)` (installed automatically with the window open): `show` only, no focus. `Some(Relaunch::Hidden)` (installed automatically from the tray): stay hidden. `None`: start as usual, so a login start stays hidden.
8. Automatic updates (optional). Leave this step out for an app where installing by itself makes no sense; the Settings card then shows no toggle. To add it, copy `auto_update.rs` next to `updater.rs` and `autoUpdate.ts` into the frontend. In `setup`, after the app state is managed:
   ```rust
   let au = auto_update::AutoUpdater::load(&home.root); // data_home.rs folder: TruongX/auto_update.json
   app.manage(std::sync::Arc::clone(&au));
   auto_update::start(
       app.handle(),
       au,
       auto_update::busy_check(my_busy_reason), // async fn(AppHandle) -> Option<String>
       auto_update::installer(|app| updater::install_update::<AppState>(app, true)),
   );
   ```
   `my_busy_reason` returns a short reason ("A recording is in progress") while anything a restart would cut short is running: recordings, exports, imports, uploads, syncs, downloads, a camera another app is using. Keep it cheap; it runs only while an update waits. Each app decides when an update is safe for it: the busy check is the app's own, and the timing constants at the top of its copy of `auto_update.rs` (`FIRST_CHECK`, `CHECK_EVERY`, `QUIET_FOR`, `RETRY_AFTER_FAILURE`) are starting values to tune per app, for example a longer `QUIET_FOR` for an app people leave running during long sessions. Register the three `auto_update::*` commands, add them to `build.rs` and `capabilities/main.json`, and pass `autoUpdate` to `UpdateSettingsCard` so the toggle shows in the Settings update section. The schedule does nothing in debug builds.

## Setup (native macOS Swift)

1. Copy `macos-swift/SignedInstall/` into the app's package and `macos-swift/release-key.swift` into `scripts/`, then replace `{{APP_NAME}}`, `{{BUNDLE_ID}}`, `{{GITHUB_OWNER}}` and `{{REPO_NAME}}`.
2. Run `swift scripts/release-key.swift generate`, paste the output of `swift scripts/release-key.swift public` into `UpdateTrust.productionPublicKeys`.
3. Run `swift scripts/release-key.swift setup-ci` once. From then on `ci-cd/apple-native/ci-macos.yml` signs `SHA256SUMS` on every release from `main`; there is no manual signing step.
4. Automatic updates are optional and follow the Tauri rules above: an **Install updates automatically** toggle next to the check toggle, off by default, signed builds only. A timer-only loop in the update checker installs when the app's `isBusy` is false and `CGEventSource.secondsSinceLastEventType(.combinedSessionState, eventType: anyInput)` is at least 10 minutes, relaunches with `NSWorkspace.OpenConfiguration.activates = false`, and remembers a failed build in `UserDefaults` for 6 hours. TruongCleaner's `UpdateChecker.swift` is the reference.
