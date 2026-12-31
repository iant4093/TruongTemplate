# CI/CD Templates

Standard GitHub Actions pipelines used across my apps. All workflows share a strict security baseline:

- **Least-privilege permissions** (`permissions: { contents: read }` at workflow level, elevated only inside the release/attestation job).
- **Commit-SHA-pinned Actions** with weekly [`dependabot.yml`](./dependabot.yml) updates.
- **`persist-credentials: false`** on `actions/checkout`.
- **PR concurrency cancellation** without cancelling in-flight `main` releases.
- **README, `docs/` and `LICENSE`-only changes skip CI** (`paths-ignore`), so they don't take a Mac runner.
- **Newer commits cancel older runs** (except a publish), and a monthly scheduled run checks that `main` still builds.
- **Repo settings to turn on once per repo:** Dependabot alerts and security updates, automatically delete head branches, and a ruleset that blocks force pushes and deletion of `main`.

## Pipelines

| Folder | Stack | Trigger & Release Flow |
| :--- | :--- | :--- |
| [`tauri-desktop/`](./tauri-desktop/) | Tauri 2 + React + Rust (`TruongPaper`, `TruongPhoto`, `TruongSync`, `TruongStream`, `TruongClips`, `TruongLauncher`, `TruongFlix`) | **Push / PR:** Vitest + `tsc` + Vite build + `cargo fmt` on Linux → macOS & Windows `clippy -D warnings` (pinned toolchain) + `cargo test --locked` + installers, each installed/opened by a launch check that verifies bundled helpers and that the app starts; installers uploaded as artifacts (main builds are updater-signed).<br>**Manual (`workflow_dispatch` with `publish: true` on `main`):** Reuses the signed installers from the push build of the same commit (waits for it if still running; builds only if none can be reused), composes the updater manifest (`latest.json`), `SHA256SUMS` and commit-log release notes, and publishes a GitHub Release (`v<major>.<minor>.<build run>`). Releases run in their own concurrency group so a merge never cancels them.<br>**Weekly ([`audit.yml`](./tauri-desktop/audit.yml)):** `cargo audit` + `npm audit --omit=dev`. **Monthly:** a scheduled build of `main`, and grouped Dependabot minor/patch and security updates ([`tauri-desktop/dependabot.yml`](./tauri-desktop/dependabot.yml)) that the `automerge` job merges once CI passes. Releases check each updater signature against the app's key before publishing. The jobs live in one shared workflow, [`.github/workflows/tauri-desktop.yml`](../.github/workflows/tauri-desktop.yml); each app's [`ci.yml`](./tauri-desktop/ci.yml) keeps only its triggers and calls it pinned to a commit, and puts app-specific steps in optional composite actions (`.github/actions/ci-prepare`, `ci-after-tests`, `ci-before-build`, `ci-after-build`). Copy [`scripts/`](./tauri-desktop/scripts/) to `.github/scripts/` and [`rust-toolchain.toml`](./tauri-desktop/rust-toolchain.toml) to the repo root. |
| [`apple-native/`](./apple-native/) | Native macOS & iOS SwiftUI (`TruongCleaner`, `TruongRoom`, `TruongCam`, `TruongNoiser`, `TruongScaler`) | **Push / PR:** Workflow & secret security checks (`actionlint`, `zizmor`, `Gitleaks`, CodeQL) + one Mac job for `SwiftLint`, Mac-hosted tests, builds and Xcode static analysis, plus a Simulator test job (apps with a slow trained-model suite skip it on PRs and run it on `main`).<br>**Push to `main`:** Packages `.dmg`/`.zip` (macOS) or unsigned device `.ipa` (iOS) + `.dSYM.zip` + `SHA256SUMS`, mints GitHub Build Provenance attestation, and publishes a verified GitHub Release. |
| [`web-aws/`](./web-aws/) | React + Vite + Python AWS SAM (`Ian Truong Photography`) | **Push to `main`:** Reusable quality gate → manifest verification + Build Provenance & CycloneDX SBOM attestations → guarded AWS OIDC SAM change-set plan/execute → public smoke test → S3/CloudFront deploy → sanitized release summary. |

## Mac installer window

[`.github/actions/mac-dmg`](../.github/actions/mac-dmg/) makes the `.dmg` every Mac app ships: a 760×520 dark window with the app's icon, an arrow and the Applications folder. The picture is drawn at build time from the app's name, so an app adds nothing of its own. The shared Tauri workflow already uses it. An app with its own packaging adds the action, pinned to a commit, and calls `"$MAKE_DMG" path/to/App.app path/to/App.dmg`.
