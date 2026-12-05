---
name: mukiflow-ui-change
description: Build or change UI screens and components that match the existing design system, are accessible, and are verified in a browser.
---

1. Reuse the repo's components, tokens and styles. No new colors, spacing or fonts outside the design system.
2. Handle every state: loading, empty, error, long text, small screens.
3. Accessibility: semantic elements, labels for inputs, keyboard focus order, visible focus, color contrast, alt text.
4. Add or update a component test. If Playwright is available, open the page with the Playwright MCP and check the change renders and the main interaction works; note what you checked.
5. Keep user-facing text consistent with existing wording; flag new copy in your handoff note.
