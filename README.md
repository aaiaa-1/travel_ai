# travel_ai (Travel AI demo)

This repository contains a small full‑stack demo called Travel AI: a Flutter frontend (`travel_ai_frontend/`) and an Express-based backend (`travel-ai-backend/`). The frontend demonstrates a simple UI that queries the backend for search results and personalized scoring. The backend provides search and personalized accuracy evaluation endpoints and includes a small user-profile/learning service (MongoDB can be used for persistence).

## Table of contents

- [Features](#features)
- [Repository structure](#repository-structure)
- [Prerequisites](#prerequisites)
- [Quickstart](#quickstart)
- [Environment variables](#environment-variables)
- [Available npm scripts](#available-npm-scripts)
- [API](#api)
- [Development notes](#development-notes)
- [Testing & demo scripts](#testing--demo-scripts)
- [Contributing](#contributing)
- [License](#license)

## Features

- Lightweight Express server written with ES modules.
- MongoDB connection helper (for user profiles / persistent state).
- Search endpoint backed by in-memory mock data (easy to extend).
- Accuracy/profile endpoints that simulate a personalization learning loop.

## Repository structure

Key folders and files:

- `src/` - main source code
  - `config/mongo.js` - MongoDB connection
  - `controllers/` - route controllers (search, accuracy)
  - `routes/` - route definitions mounted in `src/server.js`
  - `services/` - small service layer for scoring and profile logic
- `tests/` - simple scripts used for manual checks (e.g. personalized accuracy test)
- `scripts/` - helper demo scripts
- `package.json` - scripts and dependencies
- `travel_ai_frontend/` - Flutter frontend (see the "Frontend" section below)

## Prerequisites

- Node.js (v16+ recommended)
- A MongoDB instance (or a connection string) if you want to use persistence for user profiles. The app will attempt to connect if `MONGODB_URI` is provided.

## Quickstart

Clone the repository and install dependencies:

```bash
cd travel-ai-backend
npm install
```

Create a `.env` file at the project root (see Environment variables below). Start the dev server:

```bash
npm run dev
```

By default the server listens on port `3000` (or the value of `PORT` if set).

## Frontend (travel_ai_frontend)

The repository includes a Flutter frontend in `travel_ai_frontend/`. The frontend is a Flutter app that talks to this backend API. The frontend's base API URL is defined in `travel_ai_frontend/lib/core/config.dart` (current default: `http://localhost:3000/api/v1`).

Prerequisites for the frontend

- Flutter SDK (see https://flutter.dev/docs/get-started/install)
- An emulator, simulator, or supported device for running the app (or use web via `chrome`/`edge`).

Run the frontend locally

```bash
# from repository root
cd travel_ai_frontend
flutter pub get
# run on the default connected device
flutter run
# or run in Chrome (web)
flutter run -d chrome
```

Notes

- The frontend config points to `http://localhost:3000/api/v1` by default (see `travel_ai_frontend/lib/core/config.dart`). If you run the backend on a different host or port, update that constant or wire an environment-specific configuration.
- The frontend depends on `http` (see `pubspec.yaml`) to call the backend endpoints.
- To build a release:

```bash
# Android
flutter build apk
# iOS
flutter build ios
```

## Environment variables

Create a `.env` file to set runtime configuration. The backend currently reads the following variables:

- `MONGODB_URI` - (optional) MongoDB connection URI used by `src/config/mongo.js`.
- `PORT` - (optional) port to run the Express server on (default: `3000`).

Example `.env`:

```
MONGODB_URI=mongodb://localhost:27017/travelai
PORT=3000
```

## Available npm scripts

- `npm run dev` - start the server with `nodemon` (watches `src/`)
- `npm run test:personal-accuracy` - run the personalized accuracy test script `tests/test_personalized_accuracy.js`
- `npm run demo:personal-accuracy` - run the demo shell script in `scripts/demo_personalized_accuracy.sh`

## API

Base URL: `http://localhost:3000/api/v1`

1. Search

- Endpoint: `POST /api/v1/search`
- Body (application/json):

```json
{
  "query": "barcelona",
  "userId": "u_123"
}
```

- Response (200):

```json
{
  "query": "barcelona",
  "userId": "u_123",
  "results": [
    { "id": "s1", "title": "Hotel Ramblas Barcelona", "snippet": "..." }
  ]
}
```

2. Get user profile

- Endpoint: `GET /api/v1/accuracy/profile/:userId`
- Example: `GET /api/v1/accuracy/profile/u_123`
- Response: user profile object with `personalizedThreshold`, `stats`, and `updatedAt`.

3. Evaluate personal score

- Endpoint: `POST /api/v1/accuracy/evaluate-personal`
- Body (application/json):

```json
{
  "searchQuery": "beach hotels in nice",
  "productResult": { "id": "f2", "title": "French Riviera Boat Tour" },
  "userContext": { "userId": "u_123" }
}
```

- Response: an object like `{ "qualityScore": number, "explanation": string, "personalizedThreshold": number }`.

4. Record feedback

- Endpoint: `POST /api/v1/accuracy/feedback`
- Body (application/json):

```json
{
  "userId": "u_123",
  "resultId": "f2",
  "shownScore": 0.86,
  "userAction": "click"
}
```

- Response: the updated profile (with `personalizedThreshold`, `stats`, and `updatedAt`).

### Example cURL (search)

```bash
curl -X POST http://localhost:3000/api/v1/search \
	-H "Content-Type: application/json" \
	-d '{"query":"tokyo","userId":"u_1"}'
```

## Development notes

- The search endpoint uses an in-memory `MOCK_DATA` set (see `src/controllers/searchController.js`). It's a good starting point for prototyping and tests. Replace this with a real search index or database as needed.
- The MongoDB connection is optional. When `MONGODB_URI` is set the app will attempt to connect using `mongoose`.

## Testing & demo scripts

- `npm run test:personal-accuracy` runs a Node script in `tests/` used to exercise the personalized accuracy logic.
- `npm run demo:personal-accuracy` runs the shell demo in `scripts/demo_personalized_accuracy.sh`.

## Contributing

Contributions are welcome. A suggested flow:

1. Fork the repo
2. Create a feature branch
3. Add tests for new behavior where applicable
4. Open a PR with a clear description of the change

## License

This project is currently marked as `ISC` in `package.json`. Adjust as needed for your organization.

## Contact

If you have questions about the backend or want to extend the personalization, open an issue or reach out to the repository maintainer.
