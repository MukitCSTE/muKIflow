---
name: mukiflow-python-quality-tooling
description: Professional Python project hygiene - uv/poetry, ruff, mypy/pyright, pre-commit, pinned dependencies, packaging.
---

1. Use the repo's environment manager (uv preferred, poetry, pip-tools) and commit the lockfile; Python version pinned (.python-version / requires-python).
2. `ruff check` + `ruff format` (or black) and `mypy`/`pyright` in strict-enough mode must pass; fix, do not ignore.
3. Type hints on public functions; no wildcard imports; small modules with clear boundaries; src/ layout if the repo uses it.
4. pre-commit hooks mirror CI; secrets scanning included.
5. Dependencies added with the manager (`uv add`), minimal and maintained; dev dependencies separated.
