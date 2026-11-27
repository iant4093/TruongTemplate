# TruongTemplate

Reusable starter templates extracted from my personal apps — keeping styling, branding, in-app self-updates, desktop shell security, CI/CD pipelines, and GitHub READMEs consistent across new desktop, mobile, and web projects.

## What's inside

```text
.
├── readme/
│   └── README-TEMPLATE.md          Standard GitHub README layout used across apps
├── branding/
│   ├── APP-ICON.md                 Exact #20222B -> #1A1C27 dark slate icon spec & npx tauri icon workflow
│   └── app-icon-base.svg           1024x1024 starter squircle SVG with exact gradient background
├── styling/
│   ├── codex-dark/                 Neutral dark studio theme (TruongPaper, TruongPhoto, TruongSync, TruongStream)
│   ├── cinema-dark/                10-foot dark media/streaming theme with Tailwind + TV focus rings (TruongFlix)
│   ├── linen-editorial/            Warm light/dark editorial web theme with zero-flash theme init (Ian Truong Photography)
│   ├── ios-liquid-glass/           Dark iOS photography/imaging HUD with 44pt Liquid Glass chrome (TruongCam, TruongNoiser, TruongScaler)
│   └── macos-native-glass/         Native macOS System Settings Liquid Glass + pro neutral canvas surround (TruongCleaner, TruongRoom)
├── updater/
│   ├── README.md                   Signed GitHub Releases self-updater setup
│   ├── tauri/                      Tauri 2 Rust update commands (with quiesce/cancel safety) + React Settings card
│   └── macos-swift/                Native macOS SwiftUI GitHub Releases UpdateChecker
├── desktop-shell/
│   ├── README.md                   Cross-platform Tauri 2 window chrome, security, and OS helper overview
│   ├── WindowControls.tsx          Windows 11 custom caption buttons + maximized/fullscreen class watcher
│   ├── tauri.conf.template.json    Locked-down Tauri 2 config (CSP, ad-hoc signing, scoped shell.open, updater)
│   ├── capabilities.main.template.json  Least-privilege Tauri 2 window ACL starter
│   └── power.rs                    Cross-platform RAII SleepGuard (caffeinate / PowerCreateRequest) + battery check
└── ci-cd/
    ├── README.md                   Overview of CI/CD & release conventions
    ├── dependabot.yml              Weekly pinned GitHub Actions updates
    ├── tauri-desktop/              Push/PR checks + manual signed macOS/Windows installer release (`ci.yml`, `release.mjs`)
    ├── apple-native/               Xcode + SwiftLint + static analysis + provenance attestation (`ci-macos.yml`, `ci-ios.yml`, `check-workflows.sh`)
    └── web-aws/                    Guarded AWS OIDC SAM + CloudFront/S3 production release (`release-production.yml`)
```

## How to use

1. **Pick a style** from `styling/` — read its `STYLE.md` and copy the real CSS/Tailwind/SwiftUI files into your project.
2. **Design your app icon** from `branding/app-icon-base.svg` so the dark slate background (`#20222B` → `#1A1C27`) matches your other apps exactly.
3. **Wire up desktop shell & updates** from `desktop-shell/` and `updater/` so every app ships locked-down capabilities and checks GitHub Releases for signed updates.
4. **Copy a CI/CD workflow** from `ci-cd/` into `.github/workflows/` (plus `ci-cd/dependabot.yml` into `.github/dependabot.yml`) and replace `{{PLACEHOLDERS}}`.
5. **Copy `readme/README-TEMPLATE.md`** to your repo's `README.md` and fill in your app's details and screenshots.
