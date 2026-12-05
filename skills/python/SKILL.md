---
name: mukiflow-python
description: Python work - FastAPI/Django/Flask or scripts and data code - with typing, pytest and the repo's tooling.
---

1. Use the repo's environment tool (uv, poetry, pip-tools) and run its lint/format/type checks (ruff, black, mypy/pyright).
2. Type hints on public functions; dataclasses/pydantic models at boundaries; no mutable default arguments.
3. Web: dependency injection (FastAPI Depends), validation via schemas, async only where the stack is async.
4. Tests: pytest with fixtures and parametrize; freezegun/time injection; no network in unit tests.
5. Data/ML code: deterministic seeds, small fixtures, and do not commit data or model files.
