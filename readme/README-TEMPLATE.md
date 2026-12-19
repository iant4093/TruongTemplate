<div align="center">

<img src="public/app-icon.png" width="96" alt="{{APP_NAME}} app icon">

# {{APP_NAME}}

{{ONE_SENTENCE_DESCRIPTION}}

[![Download for macOS](https://img.shields.io/badge/Download_for_macOS-0A84FF?style=for-the-badge&logo=apple&logoColor=white)](https://github.com/{{GITHUB_OWNER}}/{{REPO_NAME}}/releases/latest/download/{{APP_NAME}}-macOS.dmg)
[![Download for Windows](https://img.shields.io/badge/Download_for_Windows-0A84FF?style=for-the-badge&logo=windows&logoColor=white)](https://github.com/{{GITHUB_OWNER}}/{{REPO_NAME}}/releases/latest/download/{{APP_NAME}}-Windows-Setup.exe)

[![CI](https://github.com/{{GITHUB_OWNER}}/{{REPO_NAME}}/actions/workflows/ci.yml/badge.svg)](https://github.com/{{GITHUB_OWNER}}/{{REPO_NAME}}/actions/workflows/ci.yml)
![Platforms](https://img.shields.io/badge/macOS_(Apple_Silicon)_%7C_Windows_x64-555555)

</div>

{{TWO_OR_THREE_SENTENCES: WHAT_IT_DOES_AND_WHAT_MAKES_IT_SAFE_OR_FAST}}

## Screenshots

<!-- Exactly 6 real screenshots of the key features, taken from the latest build with real data (no placeholders). WebP, about 1600 px wide. -->

<table>
  <tr>
    <td width="50%"><img src="docs/screenshots/1-{{SHOT_1}}.webp" alt="{{SHOT_1_ALT}}"><p align="center"><sub><b>{{SHOT_1_TITLE}}</b></sub></p></td>
    <td width="50%"><img src="docs/screenshots/2-{{SHOT_2}}.webp" alt="{{SHOT_2_ALT}}"><p align="center"><sub><b>{{SHOT_2_TITLE}}</b></sub></p></td>
  </tr>
  <tr>
    <td width="50%"><img src="docs/screenshots/3-{{SHOT_3}}.webp" alt="{{SHOT_3_ALT}}"><p align="center"><sub><b>{{SHOT_3_TITLE}}</b></sub></p></td>
    <td width="50%"><img src="docs/screenshots/4-{{SHOT_4}}.webp" alt="{{SHOT_4_ALT}}"><p align="center"><sub><b>{{SHOT_4_TITLE}}</b></sub></p></td>
  </tr>
  <tr>
    <td width="50%"><img src="docs/screenshots/5-{{SHOT_5}}.webp" alt="{{SHOT_5_ALT}}"><p align="center"><sub><b>{{SHOT_5_TITLE}}</b></sub></p></td>
    <td width="50%"><img src="docs/screenshots/6-{{SHOT_6}}.webp" alt="{{SHOT_6_ALT}}"><p align="center"><sub><b>{{SHOT_6_TITLE}}</b></sub></p></td>
  </tr>
</table>

## Features

<!-- 5 to 8 bullets, one line each: what it does, then the key technical detail in a few words. -->

- **{{FEATURE_1}}:** {{WHAT_IT_DOES}} ({{KEY_TECH}}).
- **{{FEATURE_2}}:** {{WHAT_IT_DOES}} ({{KEY_TECH}}).
- **{{FEATURE_3}}:** {{WHAT_IT_DOES}} ({{KEY_TECH}}).
- **{{FEATURE_4}}:** {{WHAT_IT_DOES}} ({{KEY_TECH}}).
- **Updates:** signed updates from GitHub Releases, installed in place, optionally while you're away.

## Install

- **macOS** (Apple Silicon, macOS 14+): open the `.dmg` and drag {{APP_NAME}} to Applications. The first time, open it from **System Settings › Privacy & Security › Open Anyway** (builds are ad-hoc signed, not notarized).
- **Windows** (x64, Windows 10 1809+ or 11): run the setup `.exe`. If SmartScreen appears, choose **More info › Run anyway**.

## Tech

| Area | Stack |
|---|---|
| App | Tauri 2 (Rust), React 19, TypeScript, Vite, Zustand |
| {{AREA}} | {{STACK}} |
| Delivery | GitHub Actions, `.dmg` and NSIS installers, signed updater (`latest.json`), `SHA256SUMS` |

## Build and test

Needs Node 22.12+, Rust 1.90+ and the [Tauri prerequisites](https://v2.tauri.app/start/prerequisites/).

```bash
npm install
npm run app:dev        # run with hot reload
npm test               # Vitest
cargo clippy --workspace --all-targets -- -D warnings && cargo test --workspace
```

CI runs the same checks and builds both installers on every push. Releases are published by running **CI** on `main` with **publish** on; installed apps update from that release.

{{APP_NAME}} is licensed under the [MIT License](LICENSE).
