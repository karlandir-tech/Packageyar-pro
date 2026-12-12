# PackageYar PRO AI backend

This small Node.js service keeps the OpenAI API key on the server and exposes
`POST /v1/assistant/chat` to the Flutter application.

## Environment

- `OPENAI_API_KEY` — required; set only in the hosting provider's secret manager.
- `OPENAI_MODEL` — optional; defaults to `gpt-6.3-astra`.
- `PORT` — optional; defaults to `8080`.
- `CORS_ORIGIN` — optional browser-origin restriction. Mobile clients do not rely on CORS.

## Run

```sh
cd backend
OPENAI_API_KEY="..." npm start
```

Health check: `GET /health`

Chat: `POST /v1/assistant/chat`

The service applies a small in-memory per-IP rate limit. Before public production
deployment, place it behind authenticated access, persistent rate limiting,
request monitoring, and a usage budget. Never place the OpenAI key in Flutter,
APK assets, GitHub source, or client-side configuration.

The Flutter app is configured at build time with
`--dart-define=PACKAGEYAR_AI_API_BASE_URL=https://YOUR_API_HOST`.
