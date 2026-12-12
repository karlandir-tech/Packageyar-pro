# PackageYar PRO AI backend

Optional Node.js backend for the offline-first PackageYar PRO app. The app's local
database and troubleshooting tools must work without this service. No ChatGPT account
or ChatGPT Plus/Pro subscription is required by app users.

## Free online AI option (default: Groq)

The backend is configured to use Groq's API-compatible chat-completions endpoint by
default. Groq currently offers a free tier with model-specific rate limits; it is
not unlimited and its availability, model list, and quotas can change. The exact
limits for the account are visible in the Groq console. When the free quota is
exhausted, the app should fall back to local offline knowledge.

- `AI_PROVIDER=groq`
- `GROQ_API_KEY` — secret key from the Groq console; server-side only.
- `GROQ_MODEL` — defaults to `openai/gpt-oss-120b`.
- Optional paid alternative: `AI_PROVIDER=openai`, `OPENAI_API_KEY`, `OPENAI_MODEL`.

Groq documents its model-specific rate limits and default inference data retention
policy here: https://console.groq.com/docs/rate-limits and
https://console.groq.com/docs/your-data. Review provider terms and data handling
before sending any user content. Do not send personal or sensitive information.

## Runtime and local run

Requires Node.js 20+. Start with `npm start`; default port is `8080`.
Health check: `GET /health`; chat endpoint: `POST /v1/assistant/chat`.

Copy `.env.example` to `.env` for local development and add the key. Never commit
real credentials, place keys in Flutter, or include them in an APK.

## Container build

From the repository root:

```sh
docker build -f backend/Dockerfile -t packageyar-ai ./backend
docker run --rm -p 8080:8080 --env-file backend/.env packageyar-ai
```

## Production readiness

This is deployment scaffolding, not a deployed service. Do not expose it publicly yet.
Before public launch, add app-to-server authentication, persistent rate limiting,
request monitoring, abuse controls, a usage budget, and a privacy notice. The current
in-memory per-IP limit is temporary and resets on process restart. Restrict CORS to
the actual web origin if browser clients are ever used.

The Flutter app receives its backend URL at build time via
`--dart-define=PACKAGEYAR_AI_API_BASE_URL=https://YOUR_API_HOST`. Keep it unset
until hosting and server security are configured. Offline features must never depend
on this URL or on online AI availability.

## Product policy

PackageYar is free at this stage. Users do not need a ChatGPT Free, Plus, or Pro
account. A provider's free API tier is separate from ChatGPT subscriptions and has
its own limits and data terms. Future paid tiers require an explicit product decision.
