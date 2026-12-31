# Remotify Gateway

A Cloudflare Worker, managed with the `cf` CLI and built with Vite, that lets
the app generate remotes without the user's own API key. It holds a shared
Anthropic key and allows each device a set number of generations per calendar
month (UTC), `FREE_MONTHLY_LIMIT` in `src/config.ts`. A device's count is
deleted at the start of the next month. Users with their own key never reach
it.

## Protocol

`POST /v1/messages` takes the app's Anthropic Messages body and forwards it with
the shared key. Anthropic's reply comes back unchanged, except failures caused
by the shared key, which become a 503.

Request headers:

- `x-device-id`: hex SHA-256 of `"remotify_ir:" + ANDROID_ID`.
- `x-integrity-token`: a Play Integrity token whose `requestHash` is
  `hex(sha256(deviceId ++ "\n" ++ body))`.

Replies carry `x-free-generations-limit`, `-left` and `-reset`. Only 2xx
replies count.

Only one generation as the app sends it is accepted: the model set in
`src/policy.ts`, `max_tokens` up to 16000, and one user message with a JPEG and
a prompt of at most 50,000 characters.

Errors use Anthropic's error shape:

| Status | Type                    | Meaning                                                                                  |
|--------|-------------------------|------------------------------------------------------------------------------------------|
| 400    | `invalid_request_error` | Bad headers or body.                                                                     |
| 403    | `integrity_failed`      | Not the genuine app from Play on a genuine device.                                       |
| 429    | `free_quota_exhausted`  | No generations left this month.                                                          |
| 503    | `gateway_unavailable`   | Misconfigured, a service unreachable, or the shared key refused or over its spend limit. |

Debug builds fail the integrity check, so develop with your own key.

## Setup

Prerequisites:

- A Google Cloud project linked to the app for Play Integrity, with a JSON key
  for a service account in it.
- An Anthropic API key from a workspace with a spend limit.

In this folder:

1. Copy `.env.example` to `.env` and fill it in. This prints the JSON key on
   one line:

   ```powershell
   Get-Content -Raw key.json | ConvertFrom-Json | ConvertTo-Json -Compress
   ```

2. Deploy. This uploads the secrets from `.env`:

   ```powershell
   npm install
   npx cf auth login
   npm run deploy
   ```

3. Put the Worker URL and the project number into
   `lib/features/generation/data/gateway_config.dart`.

After deploying, `npx cf observability tail --worker remotify-gateway` streams
the Worker's logs.
