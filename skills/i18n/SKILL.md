---
name: mukiflow-i18n
description: Internationalize UI and messages - no hard-coded strings, locale-aware formats, right-to-left and plural rules.
---

1. All user-facing text goes through the repo's i18n system with keys; add every supported locale (mark missing translations, never ship keys).
2. Format dates, numbers and currency with locale APIs; store UTC, display local time.
3. Handle plurals and gender with the i18n library's rules; never concatenate translated fragments.
4. Check layout with longer languages (German) and other scripts (Bengali, Arabic/right-to-left) if supported.
5. Test at least one non-default locale.
