# TruongTemplate

Reusable starter templates extracted from my personal apps — keeping styling, CI/CD pipelines, and GitHub READMEs consistent across new desktop, mobile, and web projects.

## What's inside

```text
.
├── readme/
│   └── README-TEMPLATE.md          Standard GitHub README layout used across apps
├── styling/
│   ├── codex-dark/                 Neutral dark studio theme (Tauri desktop apps: TruongPaper, TruongPhoto, TruongSync, TruongStream)
│   ├── cinema-dark/                10-foot dark media/streaming theme with Tailwind + TV focus rings (TruongFlix)
│   ├── linen-editorial/            Warm light/dark editorial web theme with zero-flash theme init (Ian Truong Photography)
│   ├── ios-liquid-glass/           Dark iOS photography/imaging HUD with 44pt Liquid Glass chrome (TruongCam, TruongNoiser, TruongScaler)
│   └── macos-native-glass/         Native macOS System Settings Liquid Glass + pro neutral canvas surround (TruongCleaner, TruongRoom)
└── ci-cd/
    ├── README.md                   Overview of CI/CD & release conventions
    ├── dependabot.yml              Weekly pinned GitHub Actions updates
    ├── tauri-desktop/              Push/PR checks + manual signed macOS/Windows installer release (`ci.yml`, `release.mjs`)
    ├── apple-native/               Xcode + SwiftLint + static analysis + provenance attestation releases (`ci-macos.yml`, `ci-ios.yml`)
    └── web-aws/                    Guarded AWS OIDC SAM + CloudFront/S3 production release (`release-production.yml`)
```

## How to use

1. **Pick a style** from `styling/` — read its `STYLE.md` and copy the real CSS/Tailwind/SwiftUI files into your new project.
2. **Copy a CI/CD workflow** from `ci-cd/` into `.github/workflows/` (plus `ci-cd/dependabot.yml` into `.github/dependabot.yml`) and replace `{{PLACEHOLDERS}}` with your app's name, paths, and signing config.
3. **Copy `readme/README-TEMPLATE.md`** to your repo's `README.md` and fill in your app's details, badges, and screenshots.
