# Repository Hygiene & Agent Rules

Paste this into your project instructions (agent files like `AGENTS.md` and `CLAUDE.md` stay out of git) to keep every repo clean and consistent.

## Documentation Rule — `README.md` Only

- **`README.md` is the only tracked Markdown documentation file** in the repository (alongside `docs/screenshots/*.webp` images embedded in the README).
- **Do not commit** architecture guides, product plans, design-system specs, review notes, changelogs, migration guides, or scratch writeups (e.g., `PLAN.md`, `ARCHITECTURE.md`, `DESIGN.md`, `docs/*.md`).
- Keep `README.md` concise and aligned with `TruongTemplate/readme/README-TEMPLATE.md`.

## GitHub Tags

- **Every repo has up to 5 tags (GitHub topics)** in lowercase with hyphens: what the project is, in words people search for, plus a major library it's built around (e.g., `screen-recorder`, `video-editor`, `ffmpeg`).
- **Leave out the stack every app shares** (`tauri`, `rust`, `swift`, `react`), and use the same word for the same thing in every repo.
- Tags are a repo setting: `gh repo edit OWNER/REPO --add-topic "tag-one,tag-two"`, run by the repo owner.

## Keep Local-Only Work Out of Git

Never commit any of the following to a repository — keep them local and untracked (see `gitignore.template`):

- **Local agent artifacts & planning files:** `PLAN.md`, `TODO.md`, `NOTES.md`, `START_HERE.md`, `AGENTS.md`, `CLAUDE.md`, `.kiro/`, `.gemini/`, `.claude/`, `.cursor/`, `Evidence/`, `TestWork/`, `scratch/`.
- **Non-CI test, debug, and spike scripts:** one-off reproduction scripts, manual benchmarks, local smoke harnesses, prototypes, or ad-hoc data fixtures not run by CI.
- **Temporary work & build outputs:** `tmp/`, `temp/`, `*.log`, `*.part`, `dist/`, `build/`, `target/`, `node_modules/`, downloaded sidecar binaries, and local SQLite/state files.
- **Secrets & credentials:** `.env*`, signing keys (`*.key`, `*.p12`, `*.pem`), OAuth tokens, and `rclone.conf`.

## Built for Long-Term Use

Apps run for weeks and hold years of data, so every app follows these rules:

- **Bound everything that grows:** logs rotate with a size cap, caches and thumbnails have a size or count limit, and run or history lists keep a fixed number of entries.
- **Clean up after work:** temp files, partial downloads and scratch folders are removed when a job finishes or fails, and leftovers are swept on the next launch.
- **Stay idle when hidden:** no polling, timers or animation while a window is closed or minimized; wake on events instead.
- **Scale with the library:** list and grid views are virtualized, large scans are paged or streamed, and heavy work runs off the UI thread.
- **Menu bar popovers show everywhere:** tray/menu bar panels must also open over full-screen apps on macOS.
- **Releases are automatic:** CI signs and publishes from `main`; never add a manual signing step.

## Security Basics

- **Local servers answer only this computer:** bind to `127.0.0.1`, reject any `Host` that isn't `127.0.0.1` or `localhost`, and never send `Access-Control-Allow-Origin: *`.
- **Pin every download a build ships:** check bundled tools (ffmpeg, AI runtimes) against a SHA-256 hash before extracting, in the installer build and in CI alike.
- **Act only on well-formed app links:** check a custom URL scheme's host and parameters before it can stop or change anything.
- **Ask for only what's used:** declare only the OS permissions the app actually requests, and gate anything that runs a program behind a stored, per-file approval.
- **Keep public CI logs clean:** mask encoded tokens with `::add-mask::` and never print private repo names, paths or file lists.
- **Keep dependencies patched:** update packages flagged by `cargo audit` / `npm audit` during reviews.

## Pre-Commit Check

Before every commit or push:

1. Run `git status` and inspect every untracked and modified file.
2. Verify no extra `.md` docs, agent artifacts, non-CI scripts, or temp files are staged.
3. Run the repo's CI checks locally (lint, typecheck, unit tests, build).
