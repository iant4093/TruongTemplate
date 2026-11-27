# Linen Editorial (Web Portfolio & Client Galleries)

**Used by:** `Ian Truong Photography` (`iantruongphotography.com`)

A tactile, print-inspired light-and-dark editorial design system built on Tailwind CSS v4 + CSS custom properties. Designed for photography portfolios, essays, and public web apps that feel like warm archival paper rather than SaaS templates.

## Files

- [`linen.css`](./linen.css) — Tailwind v4 `@theme` warm palette, typography (`Playfair Display` / `Iowan Old Style` + `Inter` / `Helvetica Neue`), sharp hairline borders, editorial masthead, and animated underline navigation.
- [`dark-theme.css`](./dark-theme.css) — Warm espresso-dark palette (`html[data-theme="dark"]` / `.linen-site[data-theme="dark"]`) with subtle inset highlights and offset print-card drop shadows.
- [`theme-init.js`](./theme-init.js) — Zero-flash, strict-CSP-compatible head script that restores the user's light/dark preference and updates `<meta name="theme-color">` before first paint.

## Design Philosophy

1. **Warm archival palette (Light & Dark)**
   - **Light:** Linen cream `#f3efe6` / `#e9e2d5`, deep charcoal ink `#231f1a`, warm amber accent `#8a6a4f` (`#644833` dark), hairline warm border `#cfc5b7`.
   - **Dark:** Deep umber `#171613` / `#211f1b`, warm parchment ink `#eee7da`, brightened amber `#bd9675` (`#d5ad89` accent), muted border `#514b43`.
2. **Sharp editorial geometry** — Almost zero border radius (`0px` on inputs/buttons/nav tiles, max `2px` on cards) paired with `1px` crisp borders and subtle solid-offset editorial shadows (`5px 6px 0 rgba(0,0,0,0.18)` in dark mode).
3. **Classic serif + tracked uppercase sans** — Editorial serif display headings (`Iowan Old Style` / `Playfair Display`) paired with tracked uppercase `0.67rem` (`0.15em` letter-spacing) navigation links that reveal a `1px` sliding underline on hover.
4. **Accessible & mobile-aware** — Safe-area-inset padding for notched mobile viewports, `1px` amber focus rings with `4px` offset, skip link, and automatic `backdrop-filter: none` on coarse touch pointers for smooth mobile scrolling.
