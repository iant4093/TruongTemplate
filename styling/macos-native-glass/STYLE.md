# macOS Native Liquid Glass & Pro Canvas

**Used by:** `TruongCleaner` (System Settings Liquid Glass utility) & `TruongRoom` (pro color-managed macOS editor)

Native AppKit / SwiftUI styling for first-party-feeling macOS apps. Zero custom chrome: standard `NavigationSplitView`, grouped `Form`, semantic system colors, SF Symbols inside System Settings–style gradient icon tiles, and accessibility-safe Liquid Glass floating controls.

## Files

- [`NativeMacTheme.swift`](./NativeMacTheme.swift) — Reusable SwiftUI components: `IconTile` (System Settings colored rounded-square glyph tile), `PageHeader`, `FloatingGlass` (Liquid Glass capsule with automatic `accessibilityReduceTransparency` fallback), and `ProCanvasTheme` (color-neutral `0.12` sRGB photo surround + semantic macOS surfaces).

## Design Philosophy

1. **Standard macOS components first** — `NavigationSplitView`, `.formStyle(.grouped)`, `LabeledContent`, `Table`, `.searchable(placement: .sidebar)`, `.inspector`, `.confirmationDialog`, and `Settings` (`⌘,`). Never paint custom backgrounds behind the sidebar, toolbar, or split view.
2. **Glass on floating controls, not content** — Apply `.glassEffect(.regular, in: .capsule)` inside a `GlassEffectContainer` for floating action bars and primary toolbar buttons (`.buttonStyle(.glassProminent)`). Lists, rows, and forms stay plain.
3. **Automatic Reduce Transparency fallback** — When `@Environment(\.accessibilityReduceTransparency)` is enabled, swap Liquid Glass for `.regularMaterial` + `.separator` stroke and `.borderedProminent` buttons.
4. **System Settings icon tiles (`IconTile`)** — Continuous `RoundedRectangle` with `22.5%` corner ratio, `color.gradient` fill, subtle `0.5 pt` white `12%` inner stroke, and centered monochrome semibold SF Symbol fitted to `58%` of the tile edge (`24 pt` in sidebars/rows, `64 pt` in page headers).
5. **Color-accurate photo surround (`ProCanvasTheme`)** — For photography/color tools (`TruongRoom`), surround the image canvas with an opaque neutral gray (`sRGB 0.12, 0.12, 0.12`) while keeping inspector panels on native semantic colors (`NSColor.windowBackgroundColor`, `.controlBackgroundColor`, `.separatorColor`) so Light and Dark modes both work cleanly.
