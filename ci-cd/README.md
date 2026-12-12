# CI/CD Templates

Standard GitHub Actions pipelines used across my apps. All workflows share a strict security baseline:

- **Least-privilege permissions** (`permissions: { contents: read }` at workflow level, elevated only inside the release/attestation job).
- **Commit-SHA-pinned Actions** with weekly [`dependabot.yml`](./dependabot.yml) updates.
- **`persist-credentials: false`** on `actions/checkout`.
- **PR concurrency cancellation** without cancelling in-flight `main` releases.

## Pipelines

| Folder | Stack | Trigger & Release Flow |
| :--- | :--- | :--- |
| [`tauri-desktop/`](./tauri-desktop/) | Tauri 2 + React + Rust (`TruongPaper`, `TruongPhoto`, `TruongSync`, `TruongStream`, `TruongClips`, `TruongFlix`) | **Push / PR:** Vitest + `tsc` + Vite build → macOS & Windows `rustfmt` + `clippy -D warnings` (pinned toolchain) + `cargo test --locked` + test installers uploaded as artifacts.<br>**Manual (`workflow_dispatch` with `publish: true` on `main`):** Composes signed Tauri updater manifest (`latest.json`), `SHA256SUMS`, commit-log release notes, and publishes a full GitHub Release (`v<major>.<minor>.<run>`). |
| [`apple-native/`](./apple-native/) | Native macOS & iOS SwiftUI (`TruongCleaner`, `TruongRoom`, `TruongCam`, `TruongNoiser`, `TruongScaler`) | **Push / PR:** Workflow & secret security checks (`actionlint`, `zizmor`, `Gitleaks`, CodeQL) + `SwiftLint` + Swift unit/simulator tests + Xcode static analysis.<br>**Push to `main`:** Packages `.dmg`/`.zip` (macOS) or unsigned device `.ipa` (iOS) + `.dSYM.zip` + `SHA256SUMS`, mints GitHub Build Provenance attestation, and publishes a verified GitHub Release. |
| [`web-aws/`](./web-aws/) | React + Vite + Python AWS SAM (`Ian Truong Photography`) | **Push to `main`:** Reusable quality gate → manifest verification + Build Provenance & CycloneDX SBOM attestations → guarded AWS OIDC SAM change-set plan/execute → public smoke test → S3/CloudFront deploy → sanitized release summary. |
