---
name: mukiflow-explore-codebase
description: Find where a change belongs in an unfamiliar repo with minimal reading. Use before planning or editing code you have not seen.
---

1. Read `.mukiflow/AGENTS.md` and `.mukiflow/memory/index.md` first. If a Graphify report exists (`graphify-out/GRAPH_REPORT.md`), read it before searching.
2. Search narrowly: `git ls-files | grep`, then Grep for the exact symbol, route or config key from the ticket. Do not read whole directories.
3. Follow the call chain one hop at a time: entry point → handler → service → data. Note file:line for each hop.
4. Find the existing test for the area and how it is run.
5. Retrieve iteratively: at most 3 rounds; after each round score what you found (relevant / missing), refine the search terms, and stop early when nothing new appears.
6. Stop when you can name the files to change and the test that proves it. Report that list, not a summary of the repo.
