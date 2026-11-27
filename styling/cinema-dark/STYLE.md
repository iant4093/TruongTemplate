# Cinema Dark (Streaming / 10-Foot UI)

**Used by:** `TruongFlix`

A high-contrast, edge-to-edge cinema dark UI built with Tailwind CSS for media browsing, hero billboards, and both mouse and 10-foot TV/controller navigation.

## Files

- [`tailwind.config.js`](./tailwind.config.js) — Full cinema color palette (`nf.*`), sans font stack, and elevated card/modal shadows.
- [`cinema.css`](./cinema.css) — Tailwind layers, `Bebas Neue` condensed display wordmark, billboard layout, play/info/circle action buttons, keyboard/controller TV focus rings (`html.tv-mode` / `html.tv-focus`), and transparent native-player mode (`html.player-mode`).

## Design Philosophy

1. **Deep theater charcoal + crimson brand accent** — Background `#141414`, primary surface `#181818`, raised panels `#242424`–`#2f2f2f`, crisp `#FFFFFF` primary CTA buttons, and `#E50914` (`#F40612` hover) brand highlights.
2. **Media-first hierarchy** — `85vh` hero billboards (`min-h-[520px]`) with uppercase condensed display headlines (`clamp(2.2rem, 4.6vw, 4.5rem)`), subtle text shadows (`2px 2px 4px rgba(0,0,0,0.45)`), and horizontal poster carousels.
3. **10-foot / TV controller support** — Toggling `html.tv-mode` scales the root font to `112.5%` and hides idle cursors; `html.tv-focus` switches from mouse hover to bold `3px solid #fff` focus rings with a `1.03`–`1.05` lift (disabled under `prefers-reduced-motion: reduce`).
4. **Native video layer transparency** — Adding `html.player-mode` makes the webview shell transparent so a native hardware video player renders directly underneath with zero compositing overhead.
