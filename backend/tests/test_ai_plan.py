from fastapi.testclient import TestClient
from backend import app as service


def test_live_plan_validates_days(monkeypatch):
    monkeypatch.setattr(service.ai, "configured", lambda: True)
    monkeypatch.setattr(service.ai, "json_completion", lambda *_: {
        "days": [{"day": 1, "morning": "Explore a park", "afternoon": "Rest", "evening": "Dinner"}]
    })
    response = TestClient(service.app).post("/itineraries", json={"destination": "Goa", "days": 1, "interest": "Nature"})
    assert response.status_code == 200
    assert response.json()["mode"] == "live"
    assert response.json()["days"][0]["morning"] == "Explore a park"


def test_invalid_model_duration_rejected(monkeypatch):
    monkeypatch.setattr(service.ai, "configured", lambda: True)
    monkeypatch.setattr(service.ai, "json_completion", lambda *_: {"days": []})
    response = TestClient(service.app).post("/itineraries", json={"destination": "Goa", "days": 2, "interest": "Nature"})
    assert response.status_code == 502
