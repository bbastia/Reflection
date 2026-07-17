# LifeCompass Backend Deployment

Deploy this directory as a standalone Vercel project with the project Root Directory set to `backend`.

## Required environment

```text
OPENAI_API_KEY
OPENAI_MODEL=gpt-5.6-sol
SAFETY_HMAC_SECRET
AI_ENABLED=true
```

Use a restricted OpenAI project key. `SAFETY_HMAC_SECRET` must be a high-entropy server-only value. Set `AI_ENABLED=false` to stop model traffic without removing the deployment.

## Required Vercel Firewall rule

Before enabling the iOS judge build, publish a Vercel WAF rate-limit rule:

- Request path equals `/api/v1/compass`
- Request method equals `POST`
- Fixed window: 10 minutes
- Limit: 10 requests
- Counting key: source IP; add JA4 digest when available
- Action: Rate Limit with the default `429` response

Monitor the rule before judging, then keep it published for the full judging window. Vercel documents the dashboard workflow in [WAF Rate Limiting](https://vercel.com/docs/vercel-firewall/vercel-waf/rate-limiting).

The `x-lifecompass-install-id` header is used only to derive OpenAI’s privacy-preserving `safety_identifier`. It is embedded app input and is **not authentication**. Do not use it to grant access, identify a person, or replace production authentication, App Attest, or durable per-user quotas.

## Verification

Run with Node 24:

```bash
npm install
npm test
npm run typecheck
npm audit
```

The endpoint must return stable application error codes and must never log request bodies, reflection text, provider payloads, raw install identifiers, or secret values.
