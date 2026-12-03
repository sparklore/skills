---
trigger: glob
description: "Frontend UX craft: CJK IME composition guard, 1-click contextual controls, audio mute safety, no-reload i18n, responsive proof."
globs: "*.html, *.css, *.js, *.jsx, *.ts, *.tsx, *.templ, *.vue, *.svelte"
---

# Frontend UX & CJK IME Guardrails

1. **CJK IME Composition Guard (Mandatory)**:
   - Every `keydown` / `keyup` listener handling `Enter` or `Escape` MUST guard against active Chinese/Japanese/Korean IME composition:
     ```js
     if (e.isComposing || e.keyCode === 229) return;
     ```
2. **User-First Interaction Polish**:
   - Prefer 1-click contextual controls over multi-click drawers or scattered settings chrome.
   - Never emit unsolicited or autoplay audio without a visible, working mute/off control.
   - Never trigger a full page reload to switch i18n languages; preserve current state and URL cleanly.
   - Verify both desktop and mobile (`390x844`, `scrollWidth <= innerWidth`) layouts before declaring UI work done, and provide a clean reset path for demo/seeded UI state.
