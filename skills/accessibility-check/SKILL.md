---
name: mukiflow-accessibility-check
description: Check UI changes for accessibility - semantics, keyboard, focus, labels, contrast, motion - with evidence.
---

1. Semantics: real buttons/links/headings/lists; landmarks; one h1; no click handlers on divs.
2. Forms: every input has a visible label or aria-label; errors are announced and linked to fields.
3. Keyboard: everything reachable and usable with Tab/Enter/Space/Escape; visible focus; logical order; no focus traps (except modals, which trap and restore focus).
4. Visuals: text contrast at least 4.5:1 (3:1 for large text); information not by color alone; respects reduced motion.
5. Media: alt text for meaningful images, empty alt for decorative ones.
6. If the Playwright MCP is available, verify keyboard flow on the changed screen. Report each finding with file:line and the fix.
