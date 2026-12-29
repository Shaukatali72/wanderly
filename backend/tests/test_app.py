from fastapi.testclient import TestClient
from backend.app import app


def test_itinerary_respects_duration_and_destination():
    response = TestClient(app).post("/itineraries", json={"destination": "Jaipur", "days": 3, "interest": "Culture"})
    assert response.status_code == 200
    data = response.json()
    assert data["destination"] == "Jaipur"
    assert data["mode"] == "template"
    assert [day["day"] for day in data["days"]] == [1, 2, 3]


def test_invalid_request():
    client = TestClient(app)
    for values in [{"destination": " "}, {"days": 0}, {"days": 8}, {"interest": "Unknown"}]:
        assert client.post("/itineraries", json={"destination": "Goa", "days": 2, "interest": "Nature"} | values).status_code == 422
