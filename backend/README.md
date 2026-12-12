# PackageYar PRO AI backend

This Node.js service is an optional online companion for the offline-first Flutter app.
The app's local database and troubleshooting features must continue working when this
service is unavailable. The service is not deployed automatically.

## Runtime

- Node.js 20 or newer
- Start command: `npm start`
- Default port: `8080`
- Health check: `GET /health`
- Chat endpoint: `POST /v1/assistant/chat`

## Environment variables

Copy `.env.example` to `.env` for local development, then set:

- `OPENAI_API_KEY` — required; keep it only in the host's secret manager in production.
- `OPENAI_MODEL` — optional model identifier approved for the OpenAI project.
- `PORT` — optional; defaults to `8080`.
- `CORS_ORIGIN` — optional browser-origin restriction. Native mobile clients do not rely on CORS.

Never commit `.env`, put the API key in Flutter, or include it in an APK.

## Local run

```sh
cd backend
cp .env.example .env
# Edit .env and add OPENAI_API_KEY
npm start
```

## Container build

From the repository root:

```sh
docker build -f backend/Dockerfile -t packageyar-ai ./backend
docker run --rm -p 8080:8080 --env-file backend/.env packageyar-ai
```

## Before public production deployment

This repository contains deployment scaffolding only; it does not provision hosting,
configure DNS/TLS, or deploy the service. Do not expose the chat endpoint publicly yet.
Before production, add app-to-server authentication, persistent rate limiting, request
monitoring, abuse controls, and a usage budget. The current in-memory per-IP limit is
only a temporary safeguard and resets when the process restarts.

The Flutter app receives its server base URL at build time with
`--dart-define=PACKAGEYAR_AI_API_BASE_URL=https://YOUR_API_HOST`.
Leave this unset until hosting and server security are configured. Offline app features
must not depend on this URL or on server availability.


## Current product policy

The app is intended to be free to use at this stage. Users do not need a ChatGPT
Free, Plus, or Pro account to use PackageYar. Until the owner explicitly configures
and deploys the backend, the in-app assistant uses only matching local offline
knowledge and does not attempt a network request. Core troubleshooting and reference
features must remain available offline.

If online AI is enabled later, API usage is billed separately to the project owner's
API account; a ChatGPT subscription does not pay for API usage. Any future user
quota or paid tier requires a separate product decision and must not silently
disable existing offline features.
