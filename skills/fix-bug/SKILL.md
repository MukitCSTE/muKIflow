---
name: mukiflow-fix-bug
description: Fix a reported bug by reproducing it first, then making the smallest change that removes the cause.
---

1. Reproduce: write a test (or a command) that fails the way the ticket describes. If you cannot reproduce it, stop and say what you tried.
2. Find the cause, not the symptom. Explain it in one sentence in the commit message.
3. Make the smallest fix. Check other callers of the changed code for the same bug.
4. The reproduction test must now pass, and the full test suite must stay green.
