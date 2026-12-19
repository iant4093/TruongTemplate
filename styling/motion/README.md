# Motion

The same motion in every app: short fades and moves, one set of speeds, and nothing moves when Reduce Motion is on.

- Desktop apps: `codex-dark/motion.css` with `desktop-shell/motion.ts` (see `codex-dark/STYLE.md`, **Motion**).
- SwiftUI apps: `Motion.swift` here. Copy it next to `AppTheme.swift`, then use `withMotion`, `.motion(value:)`, `.listMotion(value:)`, `.rollingNumber(_:)` and `.doneBounce(_:)` in place of raw animations.
- iPhone haptics: `.sensoryFeedback(.success, trigger:)` when a job finishes or a photo is saved, `.impact` on capture and delete, `.selection` when a pick changes.

Speeds: fast 120 ms, normal 180 ms, slow 260 ms.
