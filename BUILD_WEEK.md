# LifeCompass — OpenAI Build Week 2026

## Competition Position

**Track:** Apps for Your Life
**Submission:** [OpenAI Build Week on Devpost](https://openai.devpost.com/)
**Deadline:** July 21, 2026 at 5:00 PM PDT, which is July 22, 2026 at 5:30 AM IST.

LifeCompass is entering as a native iOS reflection and behavior-change app. The competition version is not a generic journal chatbot. Its flagship feature is **Compass Loop**:

> LifeCompass turns a week of lived evidence into one cited hypothesis, one user-approved seven-day experiment, and one measured lesson.

The product loop is:

```text
Observe → Reflect → Understand → Commit → Follow up → Learn
```

## Before and After Evidence

The repository baseline commit is:

```text
f662a06 chore: capture pre-build-week app baseline
```

That commit captures the pre–Build Week app: local goals, habits, check-ins, charts, reminders, weekly reflection prompts, and a lightweight client-side AI layer.

All competition work after that commit must remain attributable through:

- dated Git commits;
- the plan in `docs/superpowers/plans/2026-07-16-compass-loop.md`;
- Codex task history;
- the final Codex `/feedback` session identifier required by Devpost;
- a README section that explicitly separates the baseline from Build Week work.

## Why Compass Loop Can Win

The deep research in `research/lifecompass_build_week_2026/report.md` found that prompts, summaries, mood charts, streaks, journal chat, and generic coaching are already crowded. The stronger product gap is the transition from insight to verified action:

1. LifeCompass calculates candidate patterns locally from typed, dated records.
2. The user previews exactly what data will be sent.
3. GPT-5.6 explains one eligible candidate using strict structured output.
4. Every important claim links to supporting and counter-evidence.
5. The user edits and approves one if-then experiment.
6. The accepted action becomes a real habit and reminder.
7. LifeCompass calculates the follow-up result locally.
8. The user records Keep, Tweak, Collect More, or Stop.
9. That decision becomes a durable Personal Operating Manual entry.

The app calls observations “hypotheses,” never causal discoveries. It is a general-wellness reflection tool, not therapy, diagnosis, treatment, or crisis support.

## Judging-Criteria Story

### Quality of the idea

- One clear loop instead of an open-ended AI coach.
- AI journals understand narrative; habit trackers execute actions. LifeCompass joins both sides and measures the result.
- The compounding asset is a ledger of tested, accepted, revised, and rejected strategies—not a chat transcript.

### Implementation

- Native SwiftUI and SwiftData.
- Deterministic evidence selection, metric calculation, and follow-up verdicts.
- GPT-5.6 Sol through the Responses API with strict Structured Outputs.
- Server-side OpenAI key only, `store: false`, moderation, request limits, allowlisted identifiers, and stable application errors.
- Explicit user consent before any reflection text is sent.

### Design

- A judge can see the complete transformation as evidence → hypothesis → commitment → verdict.
- Source cards, counter-evidence, confidence language, and data-send preview make trust visible.
- One experiment per loop avoids overwhelm and keeps the existing calm editorial design.

### Potential impact

- Helps reflective but inconsistent adults move from noticing to trying and learning.
- Makes existing tracking useful by returning one concrete, inspectable decision.
- Remains valuable without AI because tracking, reminders, metrics, experiments, and follow-up are local.

## Five-Day Scope

### Required

- One deterministic candidate: outdoor time associated with lower same-day stress.
- Minimum-evidence and counter-evidence rules.
- Optional reflection context with explicit consent.
- One GPT-5.6 structured synthesis request.
- Evidence-ID and metric-ID post-validation.
- Clearly labeled local fallback.
- Editable seven-day if-then plan.
- Habit creation and reminder only after approval.
- Active experiment state and deterministic follow-up.
- Promising, Not supported, or Inconclusive result.
- Keep, Tweak, Collect more, or Stop decision.
- Personal Operating Manual entry.
- A deterministic, resettable judge persona with before, proposal-ready, and follow-up-due phases.
- A no-account, no-user-key judge path.

### Deferred

- Open-ended chat.
- Multiple simultaneous experiments.
- HealthKit, Calendar, email, banking, location, or passive sensing.
- Voice journaling or transcription.
- Vector search or semantic memory.
- Social accountability, therapist portals, or shared goals.
- Clinical claims or medical recommendations.
- Autonomous changes to goals, habits, or notifications.

## Security and Privacy Gate

The pre-existing app embeds an OpenAI key through an xcconfig and Info.plist build setting. That design must not ship.

Before any judge build:

- rotate and revoke the previously used key in the OpenAI dashboard;
- remove `OpenAIAPIKey`, `OPENAI_API_KEY`, direct `api.openai.com` calls, and bearer-token construction from the iOS target;
- remove the secret xcconfig binding from Debug and Release;
- use a hosted backend whose environment owns the restricted OpenAI project key;
- scan source, built Info.plist, and app binary strings for key material;
- update privacy copy to describe the optional backend/OpenAI transfer accurately;
- never log request bodies, reflection text, provider payloads, install identifiers, or secrets.

The app must say:

> Your tracking data stays on this device unless you choose Generate Compass. You review the summary before it is sent.

## Judge Demo

Target duration: **2 minutes 50 seconds**. The public YouTube video must remain under three minutes and audibly explain both Codex and GPT-5.6.

1. **0:00–0:20 — Problem**
   Show a week of stress, outdoor-time, habits, and a short reflection. Explain that trackers collect data but leave the user to decide what to do.
2. **0:20–0:55 — Evidence**
   Tap “Find one useful experiment.” Show the data-send preview, supporting evidence, counter-evidence, sample coverage, and hypothesis disclaimer.
3. **0:55–1:25 — GPT-5.6**
   Generate the Compass. Explain that GPT-5.6 organizes and explains an eligible local pattern; it does not invent the measurements.
4. **1:25–1:55 — Commitment**
   Edit and approve: “After lunch, walk outside for 10 minutes,” with a smaller fallback. Show the real habit in Today and the scheduled follow-up.
5. **1:55–2:25 — Follow-up**
   Switch to the seeded follow-up phase. Show adherence, baseline stress, experiment stress, and the deterministic verdict.
6. **2:25–2:45 — Learning**
   Choose Keep, Tweak, Collect more, or Stop and show the Personal Operating Manual entry.
7. **2:45–2:50 — Close**
   “One cited hypothesis, one real experiment, one measured lesson.”

The live endpoint is attempted first. A bundled response for the exact judge packet is allowed only as a visibly labeled “Demo fallback — live AI unavailable.”

## Schedule

- **July 16:** baseline, research, plan, security boundary, core contracts.
- **July 17:** deterministic evidence engine, persistence, experiment lifecycle.
- **July 18:** GPT-5.6 backend, iOS client, validation, consent.
- **July 19:** complete SwiftUI states, judge persona, follow-up, accessibility.
- **July 20:** full verification, README, architecture, screenshots, and 2:50 demo recording.
- **July 21:** submission upload and fresh-install verification only; no new feature work.

## Submission Checklist

- Public Git repository with no secrets.
- README with setup, architecture, model use, privacy, limitations, tests, and judge-demo instructions.
- Public YouTube demo under three minutes.
- Devpost fields complete.
- Codex `/feedback` session identifier recorded.
- GPT-5.6 and Codex contributions explained in the video and README.
- Hosted backend active for judging, with a kill switch and rate limit.
- Fresh clone builds without a private API key.
- Judge demo works with the live service and with the clearly labeled outage fallback.
- All evidence chips resolve to the correct local record.
- Sparse, error, fallback, active, follow-up, and completed states are present.
- No therapy, diagnosis, causality, or guaranteed-outcome claims.

## Authoritative Sources

- [OpenAI Build Week](https://openai.com/build-week/)
- [OpenAI Build Week Devpost](https://openai.devpost.com/)
- [GPT-5.6 Sol model](https://developers.openai.com/api/docs/models/gpt-5.6-sol)
- [Responses API migration](https://developers.openai.com/api/docs/guides/migrate-to-responses)
- [Structured Outputs](https://developers.openai.com/api/docs/guides/structured-outputs)
- [OpenAI data controls](https://developers.openai.com/api/docs/guides/your-data)
- [OpenAI API key safety](https://help.openai.com/en/articles/5112595-best-practices-for-api)
