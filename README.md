# TruongTemplate

Reusable starter templates extracted from my personal apps — keeping styling, branding, in-app self-updates, desktop shell security, CI/CD pipelines, and GitHub READMEs consistent across new desktop, mobile, and web projects.

## What's inside

```text
.
├── starter/                        A working blank Tauri 2 desktop app built from the shared parts below
├── scripts/
│   ├── create-app.mjs              Makes a new desktop app from starter/ and the shared files
│   └── template-sync.mjs           Keeps each app's copies of template files in step (check / update / init)
├── readme/
│   └── README-TEMPLATE.md          Standard GitHub README layout used across apps
├── repo-hygiene/
│   ├── AGENTS-TEMPLATE.md          Repo rules: README-only docs; keep agent artifacts, non-CI scripts & temp work local
│   └── gitignore.template          Standard .gitignore blocking OS junk, secrets, build outputs, and local scratch/agent files
├── branding/
│   ├── APP-ICON.md                 Exact #20222B -> #1A1C27 dark slate icon spec & npx tauri icon workflow
│   ├── app-icon-base.svg           1024x1024 starter squircle SVG with exact gradient background
│   └── make-icons.mjs              Every icon from one drawing: Mac, Windows, menu bar, sidebar, installer art
├── styling/
│   ├── codex-dark/                 Neutral dark studio theme + shared motion.css (TruongPaper, TruongPhoto, TruongSync, TruongStream, TruongClips, TruongLauncher, TruongChat, TruongFiles)
│   ├── themes/                     10 color themes and the Settings theme picker (web: gray tint + accent; SwiftUI: accent)
│   ├── motion/                     Motion.swift: shared SwiftUI animations, rolling numbers, done bounce, Reduce Motion
│   ├── cinema-dark/                10-foot dark media/streaming theme with Tailwind + TV focus rings (TruongFlix)
│   ├── linen-editorial/            Warm light/dark editorial web theme with zero-flash theme init (Ian Truong Photography)
│   ├── ios-liquid-glass/           Dark iOS photography/imaging HUD with 44pt Liquid Glass chrome + shared gallery selection (TruongCam, TruongNoiser, TruongScaler)
│   └── macos-native-glass/         Native macOS System Settings Liquid Glass + pro neutral canvas surround (TruongCleaner, TruongRoom)
├── updater/
│   ├── README.md                   Signed GitHub Releases self-updater setup
│   ├── tauri/                      Tauri 2 Rust update commands (with quiesce/cancel safety) + React Settings card + auto-check notice
│   └── macos-swift/                Native macOS UpdateChecker + SignedInstall (Ed25519-verified in-place install) + release-key.swift
├── desktop-shell/
│   ├── README.md                   Cross-platform Tauri 2 window chrome, security, single instance, and OS helper overview
│   ├── WindowControls.tsx          Windows 11 custom caption buttons + maximized/fullscreen class watcher
│   ├── ErrorBoundary.tsx           App-wide crash screen (Try Again / Reload) instead of a blank window
│   ├── Dropdown.tsx                Shared select menu (type-to-jump, keyboard, portaled) + escapeStack.ts
│   ├── tauri.conf.template.json    Locked-down Tauri 2 config (CSP, ad-hoc signing, scoped shell.open, updater)
│   ├── capabilities.main.template.json  Least-privilege Tauri 2 window ACL starter
│   ├── uninstall.rs                Clean uninstall: remove login items and helpers, keep or delete app data
│   ├── power.rs                    Cross-platform RAII SleepGuard (caffeinate / PowerCreateRequest) + battery check
│   ├── tray_popover.rs             Menu bar / tray popover that also opens over full-screen Mac apps
│   ├── mini-view/                  The tray icon's mini view frame (status, scrolling body, Open / Quit)
│   └── installer/                  Branded Windows installer (dark pages, app icon, name and tagline)
└── ci-cd/
    ├── README.md                   Overview of CI/CD & release conventions
    ├── dependabot.yml              Weekly pinned GitHub Actions updates, grouped into one PR
    ├── tauri-desktop/              Push/PR checks + manual signed macOS/Windows installer release (`ci.yml`, `release.mjs`)
    ├── apple-native/               Xcode + SwiftLint + static analysis + provenance attestation (`ci-macos.yml`, `ci-ios.yml`, `check-workflows.sh`)
    └── web-aws/                    Guarded AWS OIDC SAM + CloudFront/S3 production release (`release-production.yml`)
```

## A new desktop app

```bash
node scripts/create-app.mjs --name TruongNotes --description "Quick notes on every computer" --tags "notes,markdown-editor,sync"
```

makes `../TruongNotes`: a working app with the sidebar, Settings (Theme, Updates, About), the menu bar / tray mini view, one data folder, the error log, last page, the quit warning, the updater, the right-click menu, lint, format and tests, CI and installer art, with its icons drawn from `icon.svg`. It prints the remaining one-time steps (create the GitHub repo, the tag and signing key commands only the repo owner can run).

Every desktop app keeps its own copy of the shared files, listed in its `template.lock.json`. CI runs `node scripts/template-sync.mjs check` and shows a warning for a copy changed in the app or one the template has a newer version of; `node scripts/template-sync.mjs update` brings in the newer ones through the app's own pull request, where its tests run first.

## How to use

1. **Set repo hygiene first** — copy this repo's `LICENSE` (MIT) to your repo root, copy `repo-hygiene/gitignore.template` to `.gitignore` and paste `repo-hygiene/AGENTS-TEMPLATE.md` into your project instructions (enforces `README.md` as the only tracked doc and keeps local agent artifacts, non-CI test scripts, and temp work out of git).
2. **Pick a style** from `styling/` — read its `STYLE.md` and copy the real CSS/Tailwind/SwiftUI files into your project. Codex Dark apps also get `styling/themes/` (Settings › Theme).
3. **Design your app icon** from `branding/app-icon-base.svg` so the dark slate background (`#20222B` → `#1A1C27`) matches your other apps exactly.
4. **Wire up desktop shell & updates** from `desktop-shell/` and `updater/` so every app ships locked-down capabilities and checks GitHub Releases for signed updates.
5. **Copy a CI/CD workflow** from `ci-cd/` into `.github/workflows/` (plus `ci-cd/dependabot.yml` into `.github/dependabot.yml`) and replace `{{PLACEHOLDERS}}`.
6. **Copy `readme/README-TEMPLATE.md`** to your repo's `README.md`, fill in your app's details and add exactly 6 real screenshots of its key features. Keep it short: one sentence under the name, a short paragraph, one line per feature.
7. **Tag the GitHub repo** with up to 5 topics that say what the app is, plus a major library it's built around, not the stack every app shares: `gh repo edit iant4093/YourApp --add-topic "screen-recorder,video-editor,ffmpeg"`.
