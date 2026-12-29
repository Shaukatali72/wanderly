import pytest
from fastapi.testclient import TestClient
from backend.deploy import create_deploy_app


def test_protected_deployment(monkeypatch, tmp_path):
    monkeypatch.setenv("PORTFOLIO_ACCESS_TOKEN", "example-reviewer-token-" + "x" * 20)
    monkeypatch.setenv("FINORA_DB", str(tmp_path / "finora.sqlite"))
    monkeypatch.setenv("PULSE_DB", str(tmp_path / "pulse.sqlite"))
    client = TestClient(create_deploy_app())
    assert client.get("/health").status_code == 200
    assert client.get("/openapi.json").status_code == 401
    assert client.get("/openapi.json", headers={"Authorization": "Bearer example-reviewer-token-" + "x" * 20}).status_code == 200


def test_missing_token_fails_closed(monkeypatch):
    monkeypatch.delenv("PORTFOLIO_ACCESS_TOKEN", raising=False)
    with pytest.raises(RuntimeError):
        create_deploy_app()
