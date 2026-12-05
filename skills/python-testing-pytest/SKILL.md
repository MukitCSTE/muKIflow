---
name: mukiflow-python-testing-pytest
description: Test Python with pytest - fixtures, parametrize, mocking at boundaries, async tests, coverage, Testcontainers.
---

1. Plain asserts, descriptive test names, @pytest.mark.parametrize for variations; fixtures in conftest.py scoped appropriately.
2. Mock at boundaries (respx/httpx mocks, monkeypatch, freezegun/time-machine); never mock the code under test.
3. Async code with pytest-asyncio/anyio; FastAPI via TestClient/httpx AsyncClient with dependency overrides.
4. Databases and brokers via Testcontainers or the repo's docker compose; factories for test data.
5. `pytest -q` plus coverage (`pytest --cov`) for changed code; markers to separate slow/integration tests.
