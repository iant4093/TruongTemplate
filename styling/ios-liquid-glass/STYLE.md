# iOS Liquid Glass Dark (Mobile Camera & Imaging HUD)

**Used by:** `TruongCam`, `TruongNoiser`, `TruongScaler`

A dark-forced, media-first iOS SwiftUI design system built around pure-black letterbox viewports, floating 44 pt interactive Liquid Glass circular buttons, and restrained white/yellow camera instrumentation.

## Files

- [`LiquidGlassChrome.swift`](./LiquidGlassChrome.swift) — Reusable SwiftUI views & modifiers: `ViewerGlassIcon`, `ViewerHeaderBar`, `ViewerBottomScrim`, `PhotoSettingsStrip`, `PrecisionControlWell`, and `CameraPressStyle`.
- [`gallery/`](./gallery) — Photos-style gallery selection shared by all three apps: `GallerySelectionGesture` (drag across cells to select a range, with edge auto-scroll), `GalleryRangeSelection` (the range math, frozen at touch down so reversing restores the old selection) and `GalleryTrashConfirmation` (Move to Trash, Recover and Permanently Delete prompts anchored to the button). Set `GalleryItemID` to your cell id type and name your Recently Deleted place in the Move message.

## Design Philosophy

1. **Always-dark media canvas** — Root scenes apply `.preferredColorScheme(.dark)` over `Color.black.ignoresSafeArea()` so RAW captures, HDR previews, and split before/after comparisons sit against true OLED black with zero color cast.
2. **White contextual chrome, reserved accent** — Contextual navigation controls and sheet actions stay `.tint(.white)`. The app `AccentColor` (or `Color.yellow` in manual camera controls) is reserved strictly for active manual overrides, auto-indicator states, or primary system roles — never flooding every button with color.
3. **44×44 pt interactive Liquid Glass HUD buttons** — Every viewer/toolbar icon uses `Image(systemName:)` at `17 pt` medium inside a `44×44 pt` `.glassEffect(.regular.interactive(), in: Circle())` target, framed by subtle `.black.opacity(0.7)` → `.clear` linear gradient scrims top and bottom.
4. **Rounded technical metadata readouts** — Single-line EXIF / capture settings sit cleanly below the fitted photo (`1/20s · ISO 1000 · f/1.6 · 26 mm`) in `.font(.system(.caption, design: .rounded).weight(.medium))` at `.white.opacity(0.85)`.
5. **Fixed control wells & accessibility** — Adjustment panels occupy a reserved height so toggling controls never shifts the viewfinder or shutter button. Every transition checks `@Environment(\.accessibilityReduceMotion)` and every interactive target stays ≥ 44 pt.
