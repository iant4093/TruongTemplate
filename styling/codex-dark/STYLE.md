# Codex Dark Studio

**Used by:** `TruongPaper`, `TruongPhoto`, `TruongSync`, `TruongStream`, `TruongClips`

A dark-only, neutral-gray desktop studio aesthetic inspired by Codex / Apple pro tools. Zero saturated chrome — color is reserved strictly for media previews and muted semantic status pills (green ok, warm amber warning, muted red error, soft blue info).

## Files

- [`theme.css`](./theme.css) — Complete, drop-in stylesheet with CSS custom properties, desktop shell grid, macOS/Windows window chrome, buttons, inputs, toggles, segmented controls, glass dropdowns, tables, slide-over inspector drawer, toasts, and modal dialogs.

## Design Philosophy

1. **Neutral gray surface ladder** — No blue-tinted dark grays and no glowing neon accents. Surfaces step cleanly by luminance so photography, video, or wallpaper content is never color-casted:
   - Sidebar: `#171717` (`--surface-sidebar`)
   - Inspector drawer: `#1b1b1b` (`--surface-inspector`)
   - Main canvas: `#202020` (`--surface-main`)
   - Card / panel: `#242424` (`--surface-card`)
   - Input / interactive control: `#292929` (`--surface-input`)
   - Borders: `#2c2c2c` subtle, `#343434` default, `#4a4a4a` strong
2. **High-contrast monochrome primary action** — Primary buttons invert to light gray/white (`#e5e5e5` fill, `#202020` ink, `#ffffff` hover) instead of loud saturated blues.
3. **Quiet semantic status colors** — Desaturated tints on dark matched backgrounds so badges never scream:
   - OK: `#8fd19e` on `#20302a`
   - Warning: `#d0b881` on `#39352c`
   - Danger: `#f0a8a8` on `#352626`
   - Info: `#9cc4f0` on `rgba(120, 170, 240, 0.14)`
4. **System typography & tabular numerals** — Native UI font stack (`-apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif`) at `13px/1.5` base, `12px` controls/metadata, `21px` `-0.5px` view titles, and `font-variant-numeric: tabular-nums` on every counter, file size, and progress stat.
5. **Cross-platform desktop shell** — Fixed `208px` sidebar + fluid `minmax(0, 1fr)` workspace, `51px` top header bar, native macOS traffic lights / frameless Windows 11 caption buttons (`46×32px` with `#c42b1c` close hover), a `320px` right slide-over inspector drawer, and a full-bordered rounded sidebar status card (`.sidebar-resources` / `.sidebar-status-trigger`: `9px` radius, `1px solid var(--border-subtle)`, `rgba(255, 255, 255, 0.025)` tint, optional `.throttle-pill` banner).
6. **App icon pairing** — Dark squircle icon with a `#1E2027` neutral dark slate background and crisp pure-white `#FFFFFF` vector glyph.

## Usage

Import `theme.css` once in `src/main.tsx` (no Tailwind required). Wrap your root layout in `.app-window-frame.studio-shell` (adding `.native-titlebar` on macOS and `.windows-caption` on Windows).

## Themes

The gray ladder above is the **Default** theme. Settings › Theme offers 9 more ([`../themes`](../themes)) that only tint the grays toward one hue and swap the accent. Every neutral gray in `theme.css` is written as `var(--n-XX, #XXXXXX)` and every accent role as `var(--accent, …)`, so the Default theme looks exactly as before. When you add a rule, write grays and accents the same way.

## Motion

[`motion.css`](./motion.css) (with `desktop-shell/motion.ts`) is the one set of animations for every app: pages fade and rise in, dialogs and menus pop in, pop-up messages slide out, buttons press, images fade in, lists show shimmer placeholders while loading, the chosen option glides in segmented controls, and colors ease between themes. Use the timings `--motion-fast` (120 ms), `--motion-normal` (180 ms) and `--motion-slow` (260 ms) with `--ease-out`. Animate only `opacity` and `transform`, never size, blur or shadows. Loops pause while the window is hidden, and all motion stops when the system asks for reduced motion.

## Copying and dragging

Text in the app's chrome (buttons, labels, the sidebar) doesn't highlight when you drag across it. Text people copy stays selectable: text boxes, paths, web addresses, errors and messages, `.mono`, `.property-value`, code, and anything with the `.selectable` class. Add `.selectable` to new text worth copying. Icons, pictures and links don't drag out of the window; mark an element `draggable="true"` to let it drag. Search boxes are `<input type="search">` with the app's own clear (×) button.
