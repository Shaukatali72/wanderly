# Wanderly

A Flutter and FastAPI travel itinerary portfolio project with a clean blue Material 3 interface. Create an itinerary draft by selecting a destination, trip length and interest.

## Actual Flutter screens

Rendered from the implemented Flutter widgets at a 390 × 844 logical-pixel viewport.

| Trip planner | Draft itinerary | Saved trips |
| --- | --- | --- |
| <img src="docs/screenshots/planner.png" width="230" alt="Trip planner"/> | <img src="docs/screenshots/itinerary.png" width="230" alt="Draft itinerary"/> | <img src="docs/screenshots/saved-trips.png" width="230" alt="Saved trips"/> |

## Implemented

- Validated destination input, 1–7-day duration and culture, nature or food choices.
- Day-by-day morning, afternoon and evening activities with reset/replan.
- Deterministic local repository and optional FastAPI endpoint, with identical input contract.
- Cubit state, repository boundary, feature-based domain/data/presentation architecture, loading and failure states.
- Save and reopen trip drafts within the current app session.
- Optional OpenAI-generated itinerary with validated day sequence and template fallback.
- API validation and Flutter widget tests.

Default mode uses trip templates; an optional configured model can suggest itinerary activities. Live generation has not been verified and output is not source-grounded. No real venues, availability, prices, hours, bookings or routing are verified. Confirm your destination details independently.

## Running locally

Flutter 3.47.8 / Dart 3.13.7; Python 3.13.

```bash
flutter pub get
flutter run
```

Optional backend:

```bash
python -m venv .venv
source .venv/bin/activate
pip install -r backend/requirements.txt
uvicorn backend.app:app --host 127.0.0.1 --port 8000
```

Android emulator debug:
```bash
flutter run --dart-define=WANDERLY_API_URL=http://10.0.2.2:8000
```

The API accepts `POST /itineraries` with destination, days and interest. Keep the demo endpoint private; use HTTPS and authenticated access before deployment. Native device networking has not been tested.

## Verification

```bash
flutter analyze
flutter test
python -m pytest -q backend/tests
```

Optional screenshot test: `CAPTURE_SCREENSHOTS=1 FLUTTER_ROOT=/path/to/flutter flutter test test/screenshots_test.dart`.

## Roadmap and design direction

![Wanderly concept board, not implemented screens](docs/design/concept.jpg)

Future work: source-grounded itinerary suggestions, maps, real destination data, persistent saved trips, authenticated accounts, offline persistence and native device integration tests.

## Hosted reviewer sandbox

Python service code stays in `backend/` in this repository; Flutter remains in `lib/`. See [deployment instructions](DEPLOYMENT.md) and the [Render Blueprint](render.yaml). The protected HTTPS gateway is deployed as a free Docker web service on Render. [Live health check](https://shaukatali-wanderly-api.onrender.com/health). Verified HTTP 200 for health and HTTP 401 for an unauthenticated application request on 29 December 2026. Live OpenAI calls and native-device connections have not been verified. Configure model/key only in server environment secrets. Free Render instances have ephemeral storage and cold starts.

**Verification scope:** Flutter static analysis, widget tests and deterministic screen captures; no claim of physical-device release certification or complete concept-board parity.
