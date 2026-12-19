# Themes

Ten color themes for Codex Dark apps: Default, Graphite, Nord, Midnight, Ocean, Forest, Mocha, Plum, Rosé and Solar. A theme changes colors only, like switching an IDE theme. Layout, sizes and fonts stay the same.

## How it works

- Every neutral gray in `codex-dark/theme.css` is `var(--n-XX, #XXXXXX)`, where `XX` is the gray level. A theme sets all `--n-XX` to grays of the same lightness, tinted toward its hue, so text keeps its contrast.
- Accent roles (primary button, switches, progress bars, focus rings, checkboxes, selected cards) use `var(--accent, …)`.
- Default sets nothing, so the fallbacks show and the app looks as it always did.
- The choice is saved in the app's `settings.json` through `desktop-shell/settings_file.rs` (`get_theme` / `set_theme`), so it survives updates, and in `localStorage` (`truong.theme`) for the first paint. Every window of the app (main, tray mini view, toasts) follows a change at once.

## Add to an app

1. Copy `themes.ts` and `ThemePicker.tsx` to `src/theme/`, and set up `desktop-shell/settings_file.rs` (register `get_theme` and `set_theme` as its header says).
2. In every window's entry file (`main.tsx`, `tray/tray-main.tsx`, …), add `import './theme/themes';` as the first import, so the theme is on before the first paint.
3. Put `<ThemePicker />` in Settings, in a section titled **Theme**.
4. Keep new CSS themeable: grays as `var(--n-XX, #XXXXXX)`, accents as `var(--accent, …)`.

Colors outside CSS, like a map style or a canvas, stay neutral.

## SwiftUI apps

`AppTheme.swift` has the same 10 themes for native apps. A theme there changes the accent, and on the Mac (`windowWash: true`) adds a faint wash of its hue over the window background.

1. Copy `AppTheme.swift` into the app (or its UI package).
2. Replace the root `.tint(...)` with `.appTheme(defaultTint: ...)`, passing the old tint so Default looks the same.
3. Put `ThemePicker()` in the app's settings `Form`.
