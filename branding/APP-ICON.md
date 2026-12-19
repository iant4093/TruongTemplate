# App Icon Brand Spec

Standard icon palette and geometry shared across every app (`TruongPaper`, `TruongPhoto`, `TruongSync`, `TruongStream`, `TruongClips`, `TruongFlix`, `TruongCleaner`, `TruongRoom`, `TruongCam`, `TruongNoiser`, `TruongScaler`, `TruongBackup`) so every app sits seamlessly next to the others in the macOS Dock and Windows Taskbar with the exact same shade of dark slate.

## Exact Colors

| Role | Hex | RGB |
| :--- | :--- | :--- |
| **Background Gradient — Top** | `#20222B` | `rgb(32, 34, 43)` |
| **Background Gradient — Bottom** | `#1A1C27` | `rgb(26, 28, 39)` |
| **Subtle Inner Rim Highlight** | `#FFFFFF` @ `7%` opacity | `rgba(255, 255, 255, 0.07)` |
| **Foreground Glyph** | `#FFFFFF` (or `#F5F6FA` soft white) | Pure monochrome white — no colored fills |

## Geometry & Rules

- **Canvas:** `1024 × 1024 px`
- **macOS Squircle Safe Area:** `824 × 824 px` centered (`100 px` margin on all sides), `185 px` corner radius (`~22.5%`).
- **Foreground Glyph:** Centered inside the `520 × 520 px` optical box, uniform stroke/cutout weight, crisp pure white only.
- **Starter SVG:** [`app-icon-base.svg`](./app-icon-base.svg) already contains the exact `#20222B` → `#1A1C27` vertical gradient squircle and rim highlight — drop your white SVG paths into the `#glyph` group.

## Generating All Platform Icons (Tauri 2)

One command does all of it from the app's folder: `node scripts/make-icons.mjs icon.svg` (the app's copy of [`make-icons.mjs`](./make-icons.mjs)) writes the bundle icons, the menu bar icon (the glyph alone), `public/app-icon.png` and the Windows installer art. The steps below are what it does.

1. Export your customized `app-icon-base.svg` to `1024×1024` PNG (`app-icon-1024.png`) and `512×512` PNG (`public/app-icon.png` for the README & in-app sidebar).
2. Generate `.icns`, `.ico`, and all PNG sizes automatically:
   ```bash
   npx tauri icon app-icon-1024.png
   ```
