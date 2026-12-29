"""Deterministic itinerary drafts. Does not invent live venues, hours or prices."""
from typing import Annotated, Literal
from fastapi import FastAPI
from pydantic import BaseModel, Field, StringConstraints

Destination = Annotated[str, StringConstraints(strip_whitespace=True, min_length=1, max_length=100)]
Interest = Literal["Culture", "Nature", "Food"]


class PlanRequest(BaseModel):
    destination: Destination
    days: Annotated[int, Field(strict=True, ge=1, le=7)]
    interest: Interest


app = FastAPI(title="Wanderly", version="0.1.0")

IDEAS = {
    "Culture": ["Explore a museum or heritage district", "Take a guided history walk", "Visit an arts or craft center"],
    "Nature": ["Find a nearby park or nature trail", "Plan a scenic viewpoint visit", "Explore a botanical garden"],
    "Food": ["Explore a local breakfast spot", "Visit a food market", "Try a regional cooking experience"],
}


@app.post("/itineraries")
def itinerary(request: PlanRequest):
    ideas = IDEAS[request.interest]
    return {
        "destination": request.destination,
        "mode": "template",
        "days": [
            {"day": index + 1, "morning": ideas[index % len(ideas)],
             "afternoon": "Choose a nearby activity and allow travel time",
             "evening": "Enjoy a local meal and review tomorrow's plans"}
            for index in range(request.days)
        ],
    }
