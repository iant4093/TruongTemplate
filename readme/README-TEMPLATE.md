<div align="center">

<img src="public/app-icon.png" width="96" alt="{{APP_NAME}} app icon">

# {{APP_NAME}}

A native macOS and Windows {{ONE_LINE_DESCRIPTION}} built in Rust and Tauri 2 — combining {{KEY_CAPABILITY_1}}, {{KEY_CAPABILITY_2}}, and {{KEY_CAPABILITY_3}} inside a unified dark studio interface.

[Download for macOS](https://github.com/{{GITHUB_OWNER}}/{{REPO_NAME}}/releases/latest/download/{{APP_NAME}}-macOS.dmg) · [Download for Windows](https://github.com/{{GITHUB_OWNER}}/{{REPO_NAME}}/releases/latest/download/{{APP_NAME}}-Windows-Setup.exe) · [Releases](https://github.com/{{GITHUB_OWNER}}/{{REPO_NAME}}/releases) · [Build status](https://github.com/{{GITHUB_OWNER}}/{{REPO_NAME}}/actions) · [Report an issue](https://github.com/{{GITHUB_OWNER}}/{{REPO_NAME}}/issues)

[![Download for macOS](https://img.shields.io/badge/Download_for_macOS-0A84FF?style=for-the-badge&logo=apple&logoColor=white)](https://github.com/{{GITHUB_OWNER}}/{{REPO_NAME}}/releases/latest/download/{{APP_NAME}}-macOS.dmg)
[![Download for Windows](https://img.shields.io/badge/Download_for_Windows-0A84FF?style=for-the-badge&logo=windows&logoColor=white)](https://github.com/{{GITHUB_OWNER}}/{{REPO_NAME}}/releases/latest/download/{{APP_NAME}}-Windows-Setup.exe)

![Tauri](https://img.shields.io/badge/Tauri-2-24C8DB?logo=tauri&logoColor=white)
![React](https://img.shields.io/badge/React-19-61DAFB?logo=react&logoColor=black)
![Rust](https://img.shields.io/badge/Rust-1.90%2B-000000?logo=rust&logoColor=white)
![Platforms](https://img.shields.io/badge/platforms-macOS_(Apple_Silicon)_%7C_Windows_x64-555555)
[![CI](https://github.com/{{GITHUB_OWNER}}/{{REPO_NAME}}/actions/workflows/ci.yml/badge.svg)](https://github.com/{{GITHUB_OWNER}}/{{REPO_NAME}}/actions/workflows/ci.yml)

</div>

---

{{OPENING_PARAGRAPH_EXPLAINING_WHAT_THE_APP_DOES_AND_WHO_IT_IS_FOR}}

{{SECOND_PARAGRAPH_HIGHLIGHTING_DATA_SAFETY_OFFLINE_DESIGN_OR_CORE_ARCHITECTURE}}

## Screenshots

Screenshots capture the live dark studio UI across the primary workflow views.

<table>
  <tr>
    <td width="50%" valign="top">
      <img src="docs/screenshots/view-1.webp" width="100%" alt="{{VIEW_1_ALT_TEXT}}">
      <p align="center"><sub><b>{{VIEW_1_TITLE}}</b> · {{VIEW_1_CAPTION}}</sub></p>
    </td>
    <td width="50%" valign="top">
      <img src="docs/screenshots/view-2.webp" width="100%" alt="{{VIEW_2_ALT_TEXT}}">
      <p align="center"><sub><b>{{VIEW_2_TITLE}}</b> · {{VIEW_2_CAPTION}}</sub></p>
    </td>
  </tr>
  <tr>
    <td width="50%" valign="top">
      <img src="docs/screenshots/view-3.webp" width="100%" alt="{{VIEW_3_ALT_TEXT}}">
      <p align="center"><sub><b>{{VIEW_3_TITLE}}</b> · {{VIEW_3_CAPTION}}</sub></p>
    </td>
    <td width="50%" valign="top">
      <img src="docs/screenshots/settings.webp" width="100%" alt="{{SETTINGS_ALT_TEXT}}">
      <p align="center"><sub><b>Settings &amp; Updates</b> · preferences, system integration, and signed GitHub Releases updates</sub></p>
    </td>
  </tr>
</table>

## Features

**{{FEATURE_GROUP_1}}**

- {{BULLET_1}}
- {{BULLET_2}}
- {{BULLET_3}}

**{{FEATURE_GROUP_2}}**

- {{BULLET_1}}
- {{BULLET_2}}
- {{BULLET_3}}

## Install

Download the latest installers from [GitHub Releases](https://github.com/{{GITHUB_OWNER}}/{{REPO_NAME}}/releases/latest). Installed apps update themselves from there.

**macOS** (Apple Silicon, macOS 14.0 or later)

1. Download [{{APP_NAME}}-macOS.dmg](https://github.com/{{GITHUB_OWNER}}/{{REPO_NAME}}/releases/latest/download/{{APP_NAME}}-macOS.dmg) and drag {{APP_NAME}} into Applications.
2. Open {{APP_NAME}}. macOS will say it can't verify the developer, because release builds are ad-hoc signed rather than notarized. Click **Done**, then go to **System Settings › Privacy & Security**, scroll down to the message about {{APP_NAME}} and click **Open Anyway**, then confirm with your password. You only need to do this once.

**Windows** (x64, Windows 10 1809 or later / Windows 11)

1. Download [{{APP_NAME}}-Windows-Setup.exe](https://github.com/{{GITHUB_OWNER}}/{{REPO_NAME}}/releases/latest/download/{{APP_NAME}}-Windows-Setup.exe) and run it.
2. If SmartScreen appears, choose **More info › Run anyway**. The installer is not code-signed.

Installed copies can check for updates from **Settings › Updates**, inspect release notes, and install signed updates in place.

## Tech stack

| Area | Technologies |
|---|---|
| App shell | Tauri 2 (Rust), WKWebView on macOS, WebView2 on Windows |
| Interface | React 19, TypeScript, Vite, Zustand, `lucide-react`, Codex neutral dark theme |
| Storage | {{STORAGE_TECH}} |
| Delivery | GitHub Actions, macOS `.dmg`, Windows NSIS installer, signed auto-updates (`latest.json`), SHA-256 checksums |

## Build locally

Requires **Node 22.12+**, **Rust 1.90 or newer** (CI pins clippy/rustfmt to 1.94.0) and the [Tauri prerequisites](https://v2.tauri.app/start/prerequisites/) for your platform.

```bash
npm install

# Desktop app with hot reload
npm run app:dev

# Release build: builds installers, signs updates, writes latest.json
npm run app:build
```

`app:build` signs updates with `~/.tauri/{{APP_SLUG}}.key` or `$TAURI_SIGNING_PRIVATE_KEY`. Generate a key once with `npx tauri signer generate -w ~/.tauri/{{APP_SLUG}}.key`. Without it, use `npx tauri build --config '{"bundle":{"createUpdaterArtifacts":false}}'` for an unsigned local build.

## Tests

```bash
# Frontend unit and component tests (Vitest)
npm test

# TypeScript check and production frontend build
npm run build

# Rust format, strict Clippy lints, and workspace unit/integration tests
cargo fmt --all -- --check
cargo clippy --workspace --all-targets --locked -- -D warnings
cargo test --workspace --locked
```

## CI and releases

Pull requests and pushes to `main` run:

1. Vitest unit tests, a TypeScript check and a production frontend build.
2. macOS and Windows builds: `rustfmt` check, strict `clippy` lints across all workspace crates, Rust unit and integration tests, and Tauri installer packaging.

Pushes to `main` produce test installers in the Actions artifacts. After desktop acceptance testing, manually run **CI** on `main` with **publish** enabled to publish a GitHub Release `v<major>.<minor>.<run number>` containing `{{APP_NAME}}-macOS.dmg`, `{{APP_NAME}}-Windows-Setup.exe`, the macOS updater archive (`{{APP_NAME}}-macOS.app.tar.gz`), `latest.json` (with the update signatures) and `SHA256SUMS`. The release notes are generated from the commit messages since the previous release, and the same list appears in the app's update prompt. Installed apps pick up the new version through `latest.json`. Pull requests and ordinary pushes never publish.

The updater signing key is stored as the `TAURI_SIGNING_PRIVATE_KEY` repository secret. Builds without it (such as fork pull requests) still produce installers, just without update signatures. GitHub Actions are pinned to commit SHAs, and Dependabot checks them weekly.

## Repository layout

```text
.
├── src/                    React desktop UI
├── crates/                 Rust workspace crates
├── src-tauri/              Tauri 2 desktop host (IPC commands, tray, updater, bundle config)
├── tests/                  Vitest unit and component tests
├── scripts/                Local release and helper scripts
├── docs/                   Screenshots
├── public/                 App icon (app-icon.png)
├── .github/                CI/release workflow and Dependabot
├── index.html              Main desktop window entry
└── README.md
```

{{APP_NAME}} is licensed under the [MIT License](LICENSE).
