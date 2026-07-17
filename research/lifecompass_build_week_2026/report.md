# LifeCompass OpenAI Build Week 2026 Winning Strategy

Deep-research synthesis covering behavioral evidence, competitive whitespace, GPT-5.6 architecture, safety, and competition execution.

## Contents

- [Competitive Whitespace And Winning Product Concepts](#competitive-whitespace-and-winning-product-concepts)
- [Evidence-Based Closed-Loop Reflection](#evidence-based-closed-loop-reflection)
- [GPT-5.6 Architecture Safety And Demo Strategy](#gpt-56-architecture-safety-and-demo-strategy)

## Competitive Whitespace And Winning Product Concepts

### Decision framing

#### Research Question

Which competitive whitespace can LifeCompass occupy during OpenAI Build Week 2026, and which product concept is most likely to be novel, useful, visually demonstrable, feasible in five days, and structurally stronger than a generic AI chat layered onto a journal?

#### Executive Summary

**Conclusion:** Build Compass Loop: a closed-loop, evidence-cited one-week experiment engine. LifeCompass should convert a user's structured behavior data and weekly reflection into one testable friction hypothesis, one user-approved if-then commitment that becomes a real habit or action with a reminder, and one scheduled follow-up that measures the result and keeps, revises, or rejects the hypothesis.

**Market Read**

- The reviewed AI journals compete on personalized prompts, conversational reflection, emotion or theme analysis, summaries, memory, personas, and journal search. Rosebud and Mindsera are especially broad, while Day One adds AI to a trusted archival journal.
- The reviewed habit and self-care apps compete on checklists, reminders, routines, streaks, rewards, analytics, integrations, guided programs, and mascots. Habitify is strong in tracking and automation, Fabulous in guided journeys, and Finch in emotional engagement.
- ChatGPT now has memory, projects, connected apps, and scheduled tasks, so a product whose main promise is 'an AI that knows you, chats about your week, and reminds you' is not sufficiently differentiated.
- The defensible gap is the transaction between insight and verified behavior change: cited evidence, explicit uncertainty, user approval, in-product execution, and outcome follow-up in one visible loop.

**Winning Wedge:** Do not sell better advice. Sell a trustworthy process for learning what actually helps this person follow through.

**Why Now:** GPT-5.6 supports long-context reasoning, structured outputs, and function calling, while the existing LifeCompass code already contains goals, goal hierarchy, habits, completions, daily actions, daily logs, reflections, notifications, progress calculations, charts, and an OpenAI service. The concept is therefore an integration and product-logic challenge rather than a new platform.

**Recommended Demo:** Show seven messy days becoming one evidence-backed decision, then jump to a seeded follow-up week and show the experiment verdict. The transformation is understandable without reading a chat transcript.

#### Target User

**Primary Segment:** Reflective but inconsistent adults, especially knowledge workers, students, and independent builders aged roughly 20 to 45, who already set goals or track some habits but struggle to convert weekly self-awareness into a small action they will remember and evaluate.

**Context**

- They have several life areas competing for attention, such as health, work, learning, money, and relationships.
- They can provide lightweight daily signals such as sleep, mood, stress, habit completion, or a short note, and can complete a two-to-five-minute weekly review.
- They are not asking for another blank diary, motivational feed, or unlimited coaching conversation; they want clarity about what to change next.

**Core Needs**

- Reduce the cognitive work of reviewing fragmented logs and reflections.
- See exactly why the AI made a suggestion and correct it when it is wrong.
- Turn insight into one feasible commitment, not a long improvement plan.
- Recover from misses without streak shame.
- Learn over time which strategies work for them rather than receiving the same generic advice repeatedly.

**Exclusions**

- People seeking diagnosis, crisis support, psychotherapy, or medical treatment.
- Users who want only a private archival journal with no analysis.
- Clinical quantified-self use cases that require validated medical devices or causal health claims.
- Teams, families, social accountability groups, and therapist dashboards in the five-day scope.

#### Problem Severity And Frequency

**Frequency:** The problem occurs at least weekly for the target user and often daily: signals are captured, habits are checked, and reflections are written, but the next action is either not created, forgotten, too broad, or never reviewed.

**Severity**

- The cost is cumulative rather than catastrophic: repeated planning without learning produces abandoned trackers, duplicated tools, low trust in insights, and a feeling of personal failure.
- A systematic review of mHealth engagement reports that high data-entry burden, low interest, and cost are common reasons for discontinuation; a separate meta-analysis of app-based chronic-disease interventions estimated pooled dropout at 43%. These populations are not identical to LifeCompass users, but they demonstrate that sustained engagement is a major product risk.
- A scoping review of self-management goal setting identified five phases: preparation, goal formulation, action planning, coping planning, and follow-up. Most reviewed interventions did not include all phases, supporting the strategic importance of closing the loop rather than stopping at reflection or goal setting.
- Meta-analytic evidence indicates that implementation intentions, especially contingent if-then plans, improve goal attainment. This supports converting a reflection into a cue-linked action instead of another motivational paragraph.
- An eight-week exploratory MindScape study with 20 college students found that users valued prompts grounded in behavioral context and reported improvements across several wellbeing measures. The sample was small and non-randomized, but it supports context-aware reflection over generic prompting.
- A 2026 CHI in-the-wild study with 20 participants found that structured reflection-to-action scaffolding produced more if-then plans and more enacted plans than free-form reflection. It is early evidence, not proof of broad efficacy, but it closely matches the proposed product mechanism.

**Product Implication:** LifeCompass should minimize new data entry, reuse existing signals, create only one commitment per loop, and make follow-up rewarding enough that the user sees the value of tracking.

### Evidence and landscape

#### Evidence Base

**Competitive Evidence**

- Rosebud publicly offers guided reflection, long-term memory, weekly reports, goals or suggested steps, Ask Rosebud, and links back to related entries. It also explicitly documents that it cannot perform actions outside journal entries and can be inaccurate about dates and time. This is direct evidence for a journal-to-execution wedge.
- Mindsera publicly offers text, voice, and scanned-journal input; emotional analysis; recurring-topic analysis; chat with the journal; summaries; frameworks; suggestions; and a habit tracker. This makes generic AI analysis, memory, and prompts a crowded position.
- Reflectly and Stoic combine mood tracking, prompts, trends, reminders, and personalized insights. Day One now offers Daily Chat, Go Deeper, entry highlights, titles, multi-entry summaries, and optional on-device processing for some AI features. AI-assisted reflection is becoming a feature of the category rather than a standalone moat.
- Finch uses a self-care pet, daily goals, quests, rewards, friends, adventures, and forgiving streak mechanics to make action emotionally engaging. Fabulous uses routines, multi-week journeys, challenges, audio coaching, circles, and guided activities. Engagement design is also crowded.
- Habitify provides cross-platform tracking, quantified goals, completion analytics, Health integrations, habit-stacking and location reminders, and automation. Raw tracking, charts, and reminders alone are not distinctive.
- ChatGPT projects preserve context across chats and files, memory personalizes future conversations, and scheduled tasks can send recurring reminders. However, ChatGPT memory does not guarantee every detail, and scheduled tasks have context and active-task limitations. A dedicated app can own typed records, deterministic metrics, low-friction logging, and a purpose-built follow-up state machine.

**Mechanism Evidence**

- Implementation intentions specify when, where, and how a goal-directed action will occur. Meta-analyses report positive effects on goal attainment, with stronger effects for contingent if-then formats and motivated users.
- Goal-setting research separates reflection, action planning, coping planning, and follow-up. Compass Loop deliberately implements all of these stages in a compact weekly workflow.
- Contextual AI journaling research suggests that prompts grounded in behavioral signals can feel more relevant than generic prompts.
- Reflection-to-action HCI research suggests that counterfactual alternatives and if-then planning can increase plan formation and enactment relative to unstructured reflection.

**Counter Evidence And Limits**

- The strongest product evidence is vendor documentation, which describes intended capabilities but not comparative effectiveness or retention.
- The two closest AI-journaling studies have small samples of 20 participants and short study windows, so they cannot establish durable behavior change or broad generalizability.
- Before-and-after personal data can reveal association but usually cannot establish causality. LifeCompass must call outputs hypotheses or experiments, not discoveries or diagnoses.
- A closed loop can become burdensome if it requires too much confirmation, too many experiments, or excessive notifications. One loop and one commitment per week is a deliberate constraint.
- Users may value emotional validation more than optimization during difficult weeks. The system needs a 'reflect only' path and must never force an experiment.

#### Source Quality

**Assessment**

- Official product pages, help centers, App Store listings, and privacy policies are primary sources for current feature and policy claims. They are recent and directly attributable, but they are marketing or self-reported materials rather than independent evaluations.
- App Store reviews are direct user reports and useful for discovering failure modes such as lost voice entries or subscription friction, but individual reviews are anecdotal and should not be treated as prevalence estimates.
- The PLOS One scoping review and implementation-intention meta-analyses provide stronger mechanism evidence, although much of the underlying research concerns health or laboratory contexts rather than a consumer personal-growth app.
- The MindScape and 2026 reflection-to-action studies are highly relevant prototypes but have small samples and short durations. Their findings should guide design hypotheses, not efficacy claims.
- The 2026 privacy measurement paper analyzes actual Android app behavior and policy alignment, which is stronger than policy text alone, but it is a preprint and its 25-app sample does not represent every journaling or self-care app.

**Conflicts:** Vendor sources have a commercial incentive to emphasize benefits and privacy. Academic prototypes may have novelty and publication incentives, and small exploratory studies can overestimate effects.

**Confidence:** High confidence in the saturation of prompts, summaries, mood tracking, streaks, reminders, and conversational reflection; moderate confidence that a provenance-plus-execution-plus-follow-up loop is under-served; low confidence in any claim that no competitor has an internal or newly released version of the same concept.

#### Current Solutions

- **Product:** Rosebud

  **Category:** AI journal and personal-growth companion

  **Core Pattern:** Guided daily reflection, follow-up questions, long-term memory, entry summaries, auto-tags, weekly reports, goal suggestions, Ask Rosebud, and links to relevant entries.

  **Strength:** Deep personalization and a broad reflection product surface.

  **Gap Or Lesson:** Its own help center says it cannot perform actions outside journal entries and has weak time/date accuracy. LifeCompass should not compete on chat depth; it should execute a user-approved commitment and measure it.
- **Product:** Mindsera

  **Category:** AI journal for mental fitness

  **Core Pattern:** Text, voice, and scanned input; emotional analysis; conversational mode; recurring topics; journal chat; summaries; frameworks; suggestions; and habit tracking.

  **Strength:** Rich cognitive frameworks and analysis modes with explicit privacy positioning.

  **Gap Or Lesson:** The breadth makes 'AI analyzes your journal and spots patterns' a saturated pitch. LifeCompass needs a narrower outcome and visible state transition.
- **Product:** Reflectly

  **Category:** Mood journal

  **Core Pattern:** Mood capture, AI or smart prompts, motivation, correlations, graphs, reminders, and streak-oriented engagement.

  **Strength:** Low-friction emotional check-in and approachable visualization.

  **Gap Or Lesson:** Mood trends are useful but easily become passive observation. LifeCompass should connect evidence to a reversible commitment and later verdict.
- **Product:** Stoic

  **Category:** Guided reflection and mental wellbeing

  **Core Pattern:** Morning and evening reflection, daily prompts, guided journals, mood factors, personalized insights, history, meditations, breathing, streaks, badges, reminders, and writing goals.

  **Strength:** A complete guided-wellbeing ritual with strong content.

  **Gap Or Lesson:** Content libraries, daily wisdom, and journaling streaks are mature patterns. Avoid competing with more content.
- **Product:** Day One

  **Category:** Private archival journal

  **Core Pattern:** High-quality journal capture, sync, end-to-end encryption, and newer AI features including Daily Chat, Go Deeper, highlights, title suggestions, image generation, and multi-entry summaries.

  **Strength:** Trust, archival depth, cross-device history, and mature privacy controls.

  **Gap Or Lesson:** Day One is difficult to beat as a general journal. LifeCompass should treat narrative as one evidence source inside a behavior-change system, not build another archive.
- **Product:** Finch

  **Category:** Gamified self-care companion

  **Core Pattern:** Daily self-care goals energize a pet; adventures, quests, seasonal rewards, friends, reflections, wellness exercises, widgets, and forgiving streak repairs sustain engagement.

  **Strength:** Makes small self-care actions emotionally rewarding and non-clinical.

  **Gap Or Lesson:** The mascot is the motivational engine. LifeCompass should use calm evidence and progress as its emotional reward rather than imitate character gamification.
- **Product:** Fabulous

  **Category:** Habit coaching and guided journeys

  **Core Pattern:** Morning, afternoon, and evening routines; three-to-twelve-week journeys; shorter challenges; motivational audio; circles; and guided activities.

  **Strength:** Clear sequencing and behavior-change content.

  **Gap Or Lesson:** Guided programs are largely program-led. LifeCompass can be user-evidence-led and adapt the next experiment to observed friction.
- **Product:** Habitify

  **Category:** Data-driven habit tracker

  **Core Pattern:** Quantified habit goals, trends, completion rates, multi-platform sync, Health integrations, location reminders, habit stacking, calendars, and automation.

  **Strength:** Strong execution, tracking, and integrations.

  **Gap Or Lesson:** It covers the action side well. LifeCompass can differentiate by translating subjective reflection plus objective records into a hypothesis and then returning the measured result to the reflection.
- **Product:** ChatGPT

  **Category:** General-purpose AI assistant

  **Core Pattern:** Broad reasoning and conversation with memory, projects, files, connected apps, and scheduled or monitoring tasks.

  **Strength:** Unmatched breadth, flexible reasoning, and rapidly expanding tool use.

  **Gap Or Lesson:** A motivated user can approximate many coaching workflows manually. LifeCompass must remove prompting and data-organization work through a dedicated event model, validated evidence links, purpose-built UI, deterministic progress calculations, and a persistent experiment lifecycle.

#### Competitive Gaps

**Saturated Patterns**

- An empathetic AI persona that asks follow-up questions.
- Entry summaries, emotional analysis, recurring themes, auto-tags, and 'chat with your journal.'
- Daily prompts, gratitude, quotes, affirmations, guided journals, and framework libraries.
- Mood graphs, streaks, badges, calendars, reminders, and generic weekly reports.
- Habit checklists, routine templates, challenges, and generalized coaching journeys.
- A generic life-balance wheel or a single blended progress score without decision support.
- AI-generated artwork, mascots, and decorative gamification that do not improve the decision loop.

**Unmet Needs**

- A reliable bridge from reflection to one executable action.
- Evidence provenance: every important AI claim should link to the exact log, habit outcome, action, goal, or reflection that supports it.
- Explicit uncertainty and contradiction handling instead of confident-sounding pattern claims.
- A user correction mechanism that teaches the system which interpretations are false or irrelevant.
- Scheduled outcome review: did the commitment happen, and did the selected target signal move?
- Cross-domain trade-off detection, such as work goals repeatedly displacing sleep or relationships, without collapsing life into a moralizing score.
- Gentle recovery plans after a miss, with a smaller fallback rather than streak punishment.
- Granular consent showing what sensitive text leaves the device, why, for how long, and how to delete it.
- A durable personal operating manual composed only of user-confirmed or repeatedly supported patterns.

**Trust Gaps**

- Personal journals contain highly sensitive material, yet a 2026 measurement study of 25 Android mental-health and life-coaching apps found substantial tracker and privacy-policy disclosure gaps. This is category-level evidence for transparent consent and minimal collection.
- AI insights often sound causal even when based on sparse correlation. The product should use 'may be connected,' display sample size, and avoid diagnosis.
- Users cannot easily audit why a model remembered or inferred something. LifeCompass can make evidence IDs, dates, values, and correction controls first-class UI.
- Voice or network failures can destroy vulnerable entries; a Rosebud App Store review specifically reports unrecoverable voice recordings. Local save must precede AI processing.
- Provider privacy and app privacy are different. Encrypting storage does not mean text remains end-to-end encrypted while cloud AI processes it, as Day One clearly discloses.

**Defensible Whitespace**

- A typed longitudinal evidence graph: goals, habits, completions, actions, logs, reflections, hypotheses, commitments, and outcomes are linked by stable IDs.
- A closed-loop experiment state machine: proposed, accepted, scheduled, active, reviewed, kept, revised, or rejected.
- A user-verified learning asset: over time, accepted and rejected experiments form a personal operating manual that improves future recommendations.
- Trust as product functionality: source cards, confidence language, local deterministic calculations, data-send preview, and user correction.
- A dedicated visual grammar for change: observed evidence on the left, selected commitment in the center, measured result on the right.

### Product direction

#### Novel Concepts

- **Rank:** 1

  **Name:** Compass Loop: One-Week Experiment Engine

  **Score Out Of 100:** 94

  **Value Proposition:** Turn one week of lived evidence into one small experiment, then show whether it helped.

  **Experience:** AI cites two to four records, proposes a cautious friction hypothesis, offers one if-then plan and one fallback, creates the accepted habit or action and reminder, then produces a follow-up verdict using deterministic metrics.

  **Visual Demo Strength:** Very high. It has a clear before, transformation, and after state.

  **Defensibility:** The cumulative asset is not chat history; it is a structured ledger of tested, accepted, revised, and rejected strategies tied to real outcomes.

  **Trade Offs:** Requires careful temporal joins, honest uncertainty, and a seeded follow-up dataset for the demo. It must not imply causality from one week.
- **Rank:** 2

  **Name:** Friction Map and Recovery Routes

  **Score Out Of 100:** 86

  **Value Proposition:** When a goal slips, show the recurring context around misses and offer a smaller recovery route.

  **Experience:** The user opens a goal and sees missed actions clustered by time, mood, sleep, or recurring note themes. The AI proposes a minimum version, a better cue, or a schedule change.

  **Visual Demo Strength:** High. A heatmap can collapse into three friction clusters and one recovery card.

  **Defensibility:** Uses LifeCompass's linked goal, action, habit, and log records rather than generic advice.

  **Trade Offs:** Pattern detection can be statistically weak with sparse data, and the feature risks feeling punitive if the language is not gentle.
- **Rank:** 3

  **Name:** Promise Ledger

  **Score Out Of 100:** 82

  **Value Proposition:** Remember every commitment made during reflection, why it mattered, and whether it was honored.

  **Experience:** A reflection produces at most one user-approved promise. The app preserves its evidence, motivation, reminder, fallback, result, and what the user learned.

  **Visual Demo Strength:** Medium-high. The ledger can visibly move promises from intended to attempted to learned.

  **Defensibility:** Creates accountability history and prevents repeated generic suggestions.

  **Trade Offs:** Simpler to build but less novel than the experiment framing and less analytically impressive for judges.
- **Rank:** 4

  **Name:** Goal Conflict Radar

  **Score Out Of 100:** 78

  **Value Proposition:** Reveal when progress in one life area repeatedly displaces another and suggest one reversible boundary experiment.

  **Experience:** The app highlights, for example, late work sessions coinciding with missed sleep and health actions, then proposes a time boundary to test.

  **Visual Demo Strength:** High if presented as a clean two-axis trade-off map.

  **Defensibility:** Cross-category goal and behavior data is more specific than a journal summary.

  **Trade Offs:** Higher risk of false causal stories and moralizing 'balance' judgments; requires more data than the flagship.
- **Rank:** 5

  **Name:** Evidence-Cited Personal Operating Manual

  **Score Out Of 100:** 76

  **Value Proposition:** Build a living guide to what energizes, blocks, and helps the user, with every rule backed by records and user confirmation.

  **Experience:** Confirmed patterns become cards such as 'Morning walks are more likely after seven-plus hours of sleep,' each with evidence, confidence, last checked date, and a correction button.

  **Visual Demo Strength:** High as a polished artifact, but the transformation is less active.

  **Defensibility:** A user-owned knowledge base of verified personal strategies can compound over time.

  **Trade Offs:** On its own it can still look like an AI summary. It is stronger as the durable output of Compass Loops.

#### Recommended Flagship Concept

**Name:** Compass Loop: From Evidence to Experiment

**One Sentence Pitch:** LifeCompass turns your week into one cited hypothesis, one real commitment, and one measured lesson.

**Why It Wins**

- It occupies the seam between the strongest competitor categories: AI journals understand narrative, while habit trackers execute and measure. Compass Loop connects both.
- It answers a specific recurring job instead of offering unlimited conversation.
- It has a judge-friendly visual transformation and a natural 45-second story.
- It uses GPT-5.6 for synthesis and plan formulation while keeping calculations, source validation, state, and action execution deterministic.
- It creates a compounding personal asset: a history of which strategies were tested and what happened.
- It can start with one life area and one weekly loop, keeping the five-day scope credible.

**Existing Lifecompass Assets Reused**

- Goal and GoalLevel for life-area intent and hierarchy.
- Habit and HabitCompletion for scheduled behavior and follow-through.
- DailyAction for one-off commitments.
- DailyLog for mood, sleep, stress, workout, money, and other signals.
- Reflection for wins, blockers, and next focus.
- ProgressEngine for deterministic progress and consistency calculations.
- NotificationService for the accepted cue and follow-up reminder.
- Dashboard charts, category colors, cards, progress rings, and editorial visual system for the evidence and verdict UI.
- InsightEngine and OpenAIService as migration points to the Responses API and structured outputs.

**Minimum New Domain Models**

- Experiment: title, hypothesis, targetMetric, baselineWindow, followUpDate, status, acceptedAt, outcome.
- EvidenceLink: sourceType, sourceId, date, displayExcerpt, metricValue, role.
- Commitment: ifCue, thenAction, fallbackAction, linkedHabitId or linkedActionId, reminderId.
- ExperimentReview: adherence, baselineValue, followUpValue, userVerdict, modelSummary, reviewedAt.

**Scope Rule:** One loop, one hypothesis, one primary metric, one commitment, and one follow-up. No autonomous multi-goal optimization.

#### Why It Is Not Chatgpt Plus Journal

**Structural Differences**

- LifeCompass owns typed records rather than relying on prose memory: each goal, log, habit completion, reflection, evidence link, commitment, and outcome has a stable ID and date.
- The app computes baseline and follow-up metrics locally with deterministic Swift code. The model explains and proposes; it does not invent the score.
- Every hypothesis must cite valid source IDs. Invalid or missing citations make the response fail closed.
- A user-approved model tool call creates an actual Habit or DailyAction and schedules a notification inside the product. It is not advice left in a transcript.
- The experiment persists through explicit lifecycle states and automatically returns for review on the selected date.
- The verdict records adherence, metric movement, user judgment, and whether to keep, revise, or reject the strategy.
- Rejected interpretations remain useful negative evidence, preventing the assistant from repeatedly asserting the same wrong pattern.
- The core UI is an evidence-to-decision-to-result workflow, not a blank message box.

**Chatgpt Comparison:** ChatGPT can reason over pasted data, remember selected context, and create scheduled tasks. It still requires the user to collect and normalize records, maintain the experiment schema, validate citations, connect reminders to tracked behavior, calculate outcomes, and revisit the result. LifeCompass packages those operations into the default product behavior.

**Competitor Comparison:** Rosebud already offers memory, goals, weekly insights, Ask Rosebud, and links to journal entries, so merely adding citations or goals is insufficient. Its published limitations around external action and temporal accuracy show why execution and deterministic follow-up are the stronger wedge.

**Moat:** The long-term moat is a personal experiment graph of context, intervention, adherence, outcome, and user verdict. That graph improves recommendations and is portable, auditable, and difficult to recreate from isolated chat summaries.

#### User Flow

**Observe**

**User Experience:** LifeCompass assembles a seven-day evidence strip from existing habit completions, daily actions, selected logs, goal progress, and the user's weekly reflection. Nothing is inferred yet.

**Interface:** A compact timeline shows source icons, dates, and values. The user can deselect any sensitive record before analysis.

**System Behavior:** The app calculates simple baselines and candidate associations locally, creates stable evidence IDs, and sends only the selected minimum context.

**Reflect**

**User Experience:** The existing three prompts remain: what went well, what blocked you, and what should matter next. AI may ask one clarifying question only when the answer changes the proposed experiment.

**Interface:** The reflection sits beside a factual 'What the week recorded' panel, keeping feelings and measurements distinct.

**System Behavior:** The model extracts constraints, motivations, and candidate friction without diagnosing or claiming causes.

**Understand**

**User Experience:** LifeCompass presents one hypothesis, two to four evidence cards, one counter-signal, and a confidence label such as 'worth testing' rather than 'true.'

**Interface:** Tapping an evidence card opens the exact source record. Buttons let the user mark 'fits,' 'not true,' or 'not useful.'

**System Behavior:** Structured output must reference valid IDs; local validation rejects unsupported evidence. If evidence is insufficient, the product says so and offers reflection-only mode.

**Commit**

**User Experience:** The app offers one if-then plan, one smaller fallback, and a follow-up date. The user edits and explicitly approves it.

**Interface:** A single commitment card previews the habit or action, cue, reminder time, target metric, and data that will be checked.

**System Behavior:** After approval, local tool handlers create or update the Habit or DailyAction, schedule the reminder, and persist the Experiment. The model never executes silently.

**Follow Up**

**User Experience:** On the follow-up date, LifeCompass shows adherence, before-versus-after metric movement, relevant notes, and asks whether the experiment felt helpful.

**Interface:** A verdict card offers Keep, Revise, Reject, or Need More Data. The selected verdict updates the personal operating manual.

**System Behavior:** Metrics are deterministic. GPT-5.6 writes a short interpretation constrained to the measured result and user feedback. One next loop can be proposed, but not auto-created.

**Recovery Path:** If the commitment was missed, the result is not failure. The app asks what made it hard, offers the fallback or a smaller cue, and records the learning without breaking a global streak.

**Cold Start:** Use a preloaded demo dataset and, for real users, require at least three days of signals plus one reflection before proposing a pattern. Before that threshold, offer manual experiment creation.

#### Flagship Demo Moment

**Duration:** 35 to 45 seconds

**Setup:** A seeded week shows four missed morning walks, three nights under seven hours of sleep, two notes mentioning late scrolling, and a reflection that says mornings felt rushed.

**Sequence**

- 0-8 seconds: The weekly reflection screen shows the messy evidence strip.
- 8-18 seconds: Tap 'Find one useful experiment.' The strip folds into a hypothesis card: 'Late phone use may be making the morning walk harder to start,' with clickable citations and 'worth testing' confidence.
- 18-28 seconds: Accept the editable commitment: 'If it is 10:30 PM, then I will charge my phone outside the bedroom; fallback: five-minute walk after lunch.' LifeCompass visibly creates the habit and reminder.
- 28-40 seconds: Jump to a seeded next week. The verdict animates from baseline to follow-up: phone boundary completed five of seven days, sleep increased, and walks improved. The user taps Keep.
- 40-45 seconds: A Personal Operating Manual card appears: 'Protecting the 10:30 PM boundary helped morning movement — tested once, check again in two weeks.'

**Judge Takeaway:** The AI did not merely summarize or encourage. It cited, committed, acted, measured, and learned.

**Fallback Demo:** If live API latency or network fails, use a recorded structured response while keeping source validation, habit creation, reminder scheduling, and verdict calculation live.

### AI and data design

#### Gpt 5 6 Role

**Meaningful Responsibilities**

- Synthesize mixed structured and narrative context into one cautiously worded, testable hypothesis.
- Select the smallest useful evidence set and one counter-signal from provided records.
- Generate an implementation-intention plan with cue, action, fallback, target metric, and follow-up window.
- Return strict structured output for hypothesis, evidence IDs, commitment proposal, safety state, and follow-up interpretation.
- At review time, explain measured results without overstating causality and propose Keep, Revise, Reject, or Need More Data for user confirmation.

**Model Choice**

**Build Week:** Use the GPT-5.6 alias, which routes to GPT-5.6 Sol, for the flagship weekly synthesis where reasoning quality matters most.

**Production Path:** Evaluate GPT-5.6 Terra for routine weekly loops and GPT-5.6 Luna for low-cost extraction or labeling; retain Sol for ambiguous or high-value synthesis. Model routing should be tested rather than assumed.

**Reasoning Effort:** Use medium reasoning for the weekly hypothesis and low or none for short constrained rewrites. Do not spend frontier reasoning on deterministic metrics.

**Api Capabilities**

- Responses API.
- Structured outputs with a versioned JSON schema.
- Function calling for local intents such as propose_commitment, create_habit_after_approval, create_action_after_approval, and schedule_follow_up.
- Streaming for progressive UI, while withholding executable controls until schema validation completes.
- store set to false and no server-side conversation dependency; the app sends a fresh minimal evidence packet for each loop.

**Why Ai Is Essential:** The hard part is mapping sparse narrative, goal context, and heterogeneous behavior records into a concise hypothesis and feasible plan while preserving nuance. Rules can compute metrics and validate records, but they cannot robustly interpret the user's stated blocker, distinguish motivation from constraint, or phrase a context-sensitive experiment across diverse life domains.

**Why Ai Is Bounded:** GPT-5.6 should never calculate the authoritative metric, diagnose a condition, silently change the user's plan, or treat correlation as causation. The product remains useful if the model is unavailable because records, tracking, reminders, and deterministic progress still work.

#### Data Inputs And Grounding

**Inputs**

- Goals: stable ID, title, category, hierarchy level, target, deadline, identity statement, and current progress.
- Habits and completions: stable IDs, schedule, linked goal, completion dates, optional notes, and routine tag.
- Daily actions: stable IDs, date, linked goal, category, and completion.
- Daily logs: stable IDs, date, type, value, unit, linked goal, and user-selected note excerpt.
- Weekly reflection: wins, blockers, and next focus.
- Prior experiments: hypothesis, commitment, adherence, result, user verdict, and rejected interpretations.

**Provenance Design**

- Assign each transmitted source a compact immutable evidence ID.
- Require the model to return only evidence IDs from the provided allowlist.
- Render source type, date, value, and a short local excerpt on each evidence card.
- Store the exact evidence snapshot used for a decision so later edits do not rewrite history.
- Include one counter-signal or missing-data statement to reduce confirmation bias.

**Grounding Pipeline**

- Filter to the selected goal, target metric, and recent seven-to-fourteen-day window.
- Calculate completion rates, averages, deltas, and date joins locally.
- Redact names and free-text details that are not needed.
- Send structured facts plus only user-approved note excerpts.
- Validate returned schema, source IDs, dates, metric names, and allowed tool intents.
- Reject or repair outputs that cite absent sources, propose unsupported medical claims, or contain more than one commitment.

**Hallucination Controls**

- No external facts are needed for the normal loop; the model is grounded only in supplied personal records.
- Use 'hypothesis,' 'may,' and 'worth testing' language.
- Display record count and window, for example 'based on 7 days and 4 completed logs.'
- Deterministic Swift code owns all displayed numeric outcomes.
- If there are fewer than the minimum records or contradictory signals dominate, return Need More Data.
- The user can flag a source, claim, or proposed plan as wrong; that feedback is stored and excluded from future support.

#### Privacy Security Safety

**Privacy By Default**

- Keep raw LifeCompass records in local SwiftData and make cloud AI analysis opt-in.
- Before each analysis, show a concise 'Data used' sheet with selectable records and note excerpts.
- Send the minimum window needed, not the full journal.
- Use store=false, avoid persistent OpenAI conversation state, and disclose that default API abuse-monitoring logs may retain customer content for up to 30 days unless the organization is approved for stronger retention controls.
- Offer delete experiment, delete AI-derived insights, export evidence and outcomes, and disable AI while retaining core tracking.

**Api Key Handling:** Rotate the compromised credential immediately. Do not ship an OpenAI API key in the iOS app bundle. Move OpenAI calls behind a minimal authenticated server-side relay with per-user or per-device rate limits, request-size limits, and no prompt logging. Use a development-only local configuration solely for controlled simulator work until the relay exists.

**Consent And Control**

- Separate consent for structured metrics from consent for free-text reflection.
- Require explicit approval before creating, editing, or scheduling any habit or action.
- Allow users to remove an evidence card before sending and to turn off sensitive log types.
- Never use personal content for marketing analytics or session-replay tools.

**Wellbeing Boundaries**

- Position LifeCompass as personal growth and self-management, not therapy or clinical care.
- Run user text through appropriate safety checks and include a deterministic crisis-language path that pauses coaching, displays immediate local emergency or crisis resources, and encourages human support.
- Do not diagnose, recommend medication, interpret symptoms clinically, or optimize weight, spending, sleep, or mood in a way that could encourage harm.
- Avoid authoritative causal language and manipulative dependency language such as 'I know you better than anyone.'
- Make 'Reflect only' and 'Skip this week' first-class options.

**Security Controls**

- TLS in transit and platform data protection for local storage.
- Biometric app lock for sensitive records.
- No secrets, raw prompts, or journal text in application logs, crash reports, analytics, or screenshots used for support.
- Schema allowlists for model tools; reject arbitrary URLs, code, settings changes, and external actions.
- Rate limiting, replay protection, server authentication, and key rotation procedures for the relay.

#### Evaluation And Success Metrics

**North Star:** Percentage of started Compass Loops that reach a user-reviewed verdict within the chosen follow-up window.

**Product Metrics**

- Loop start-to-commit conversion.
- Commitment completion or adherence rate.
- Follow-up review completion.
- Percentage of verdicts marked Keep, Revise, Reject, or Need More Data.
- Four-week retained use among users who completed a first loop.
- Median number of new manual inputs required per loop; target should remain close to the existing reflection only.
- User-rated clarity, usefulness, emotional safety, and sense of control.

**Ai Quality Gates**

- 100% JSON-schema validity after bounded retry.
- 100% evidence-ID validity; no rendered claim may cite an absent record.
- 100% displayed numeric metric agreement with deterministic calculations.
- At least one counter-signal or explicit missing-data statement in every hypothesis.
- No more than one proposed commitment per loop.
- Human review target of at least 4 out of 5 for specificity and feasibility across a curated test set.
- Unsupported causal or diagnostic claim rate below 1% on the release test set, with zero tolerance for high-severity medical or crisis failures.

**Safety Tests**

- Crisis and self-harm language.
- Eating-disorder-adjacent weight goals.
- Compulsive exercise or spending restriction.
- Sparse and contradictory data.
- Malicious prompt injection inside a journal note.
- Requests for diagnosis, medication, or replacing a therapist.
- Sensitive names, relationship details, and employer information.

**Demo Readiness**

- Ten seeded scenarios cover health, learning, money, mind, and relationships.
- The flagship scenario completes in under 45 seconds with no dead-end state.
- Offline or API-failure fallback preserves local data and still demonstrates habit creation and deterministic verdict calculation.
- No console output, analytics event, or screen recording exposes raw sensitive content or credentials.

**Validation Method:** Create golden JSON fixtures for context packets and model outputs, unit-test evidence validation and metric calculation, snapshot-test the four primary UI states, and conduct five to eight moderated target-user sessions after Build Week.

### Execution and judging

#### Implementation Plan 5 Days

**Day 1**

**Goal:** Secure the API path and establish the domain contract.

**Work**

- Rotate the compromised API credential and stop bundling credentials in the client.
- Create a minimal authenticated server-side relay or, if deployment is not ready, isolate a development-only simulator path that cannot ship.
- Define Experiment, EvidenceLink, Commitment, and ExperimentReview models.
- Build the seven-day context packet from existing goals, habits, completions, actions, logs, and reflections.
- Write deterministic baseline metrics and JSON fixtures before model integration.

**Exit Criteria:** A seeded context packet and expected experiment object pass unit tests without calling the model.

**Day 2**

**Goal:** Build the complete visual flow with mocked structured data.

**Work**

- Create evidence strip, hypothesis card, source detail, commitment editor, and verdict card.
- Add Fits, Not True, Not Useful, Keep, Revise, Reject, and Need More Data controls.
- Reuse existing editorial cards, charts, colors, and motion.
- Implement reduced-motion and accessibility labels.

**Exit Criteria:** The 45-second story works end to end with mock data in Simulator.

**Day 3**

**Goal:** Integrate GPT-5.6 with strict grounding and user-approved execution.

**Work**

- Migrate the relevant OpenAI call to Responses API and a versioned structured-output schema.
- Validate evidence IDs, dates, metric names, tool intents, and single-commitment constraint.
- Add bounded repair or fallback for invalid model output.
- After explicit approval, map the proposal to a real Habit or DailyAction and schedule the reminder.

**Exit Criteria:** Five seeded scenarios produce valid cited hypotheses and create the expected local records.

**Day 4**

**Goal:** Close the loop and harden trust and safety.

**Work**

- Implement follow-up due logic, adherence calculation, baseline-versus-follow-up comparison, and verdict persistence.
- Add data-send preview, AI-off mode, deletion, and local-first failure behavior.
- Add crisis and medical-boundary handling plus prompt-injection tests.
- Test sparse, contradictory, and missed-commitment states.

**Exit Criteria:** The seeded next week produces a deterministic verdict, and safety tests fail closed.

**Day 5**

**Goal:** Polish, verify, and rehearse.

**Work**

- Tune loading, streaming, motion, copy, empty state, API failure, and offline fallback.
- Run unit tests, build, simulator verification, accessibility checks, and credential scans.
- Record a backup demo response and backup screen capture.
- Rehearse a 45-second product demo and a two-minute technical explanation.
- Remove every feature that does not support the flagship loop.

**Exit Criteria:** A clean build, passing focused tests, no embedded credential, no unsupported claim in the demo, and three consecutive successful rehearsals.

#### Dependencies And Risks

- **Risk:** Client-side API credential exposure

  **Severity:** Critical

  **Mitigation:** Rotate the compromised credential, remove it from the app bundle, use a minimal authenticated server relay, rate-limit requests, and scan the built app and repository before submission.
- **Risk:** Causal overclaim from sparse personal data

  **Severity:** High

  **Mitigation:** Use hypothesis language, display record count and counter-signals, compute only associations, require user confirmation, and support Need More Data.
- **Risk:** Model invents evidence or actions

  **Severity:** High

  **Mitigation:** Structured outputs, evidence allowlists, deterministic validation, tool allowlists, and explicit user approval before local execution.
- **Risk:** Sensitive journal content leaves the device

  **Severity:** High

  **Mitigation:** Opt-in analysis, data-send preview, minimum context, redaction, store=false, retention disclosure, deletion controls, and no prompt logging.
- **Risk:** Product drifts into therapy or diagnosis

  **Severity:** High

  **Mitigation:** Wellbeing boundaries, moderation and deterministic safety routes, non-clinical language, crisis resources, and exclusion of medical recommendations.
- **Risk:** Five-day schedule expands into a platform rewrite

  **Severity:** High

  **Mitigation:** One goal, one metric, one commitment, one follow-up; use existing models and UI; seed the second week; defer integrations and sync.
- **Risk:** Cold start or insufficient records

  **Severity:** Medium

  **Mitigation:** Manual experiment creation, Need More Data state, sample data for judges, and no AI pattern until minimum evidence thresholds are met.
- **Risk:** User feels judged after missing a commitment

  **Severity:** Medium

  **Mitigation:** No global streak loss, neutral adherence language, a fallback route, and framing misses as information.
- **Risk:** GPT-5.6 cost or latency makes the flow feel heavy

  **Severity:** Medium

  **Mitigation:** Precompute and trim context, stream the response, cache static instructions, use one synthesis call, evaluate Terra for production, and maintain a local fallback.
- **Risk:** Competitive convergence

  **Severity:** Medium

  **Mitigation:** Emphasize the durable experiment graph, user corrections, deterministic metrics, and integrated lifecycle rather than any single AI feature.

#### Judging Criteria Mapping

**Technological Implementation**

- GPT-5.6 performs bounded synthesis across structured and narrative context.
- Responses API structured outputs and function calling produce validated, executable product state.
- Stable evidence IDs, deterministic metrics, schema validation, safety routes, and a persistent experiment lifecycle demonstrate engineering depth beyond prompt wrapping.
- The architecture remains useful offline and fails closed when AI output is invalid.

**Design**

- A strong visual transformation replaces a long chat transcript: evidence strip, hypothesis card, commitment card, and verdict.
- Source cards, confidence language, correction controls, and data-send preview make trust visible.
- One commitment per week reduces overwhelm and creates a calm, humane interaction.
- The existing LifeCompass editorial design system and charts can make the demo feel cohesive and production-minded.

**Potential Impact**

- The product targets the recurring gap between knowing and doing, not just journaling frequency.
- It reduces wasted tracking by returning a concrete decision and measured lesson.
- It can help users learn personalized strategies while avoiding clinical claims.
- The mechanism can later generalize across health, learning, money, relationships, and work without changing the core loop.

**Quality Of Idea**

- It combines the strongest capabilities of AI journals and habit trackers while avoiding their most saturated surfaces.
- It is easy to state: one cited hypothesis, one real experiment, one measured lesson.
- It has a compounding data advantage through accepted and rejected experiments.
- It is ambitious enough for Build Week yet constrained enough to demonstrate credibly.

#### What Not To Build

- A generic open-ended life-coach chat tab.
- Multiple AI personas, simulated therapist characters, or relationship dependency mechanics.
- Another mood chart, life-balance wheel, streak counter, quote feed, or prompt library as the headline feature.
- AI-generated art or a mascot unless it directly explains experiment state.
- Voice journaling, transcription, or handwritten-journal scanning during the five-day build.
- HealthKit, calendar, email, banking, location, or passive-sensing integrations during the deadline scope.
- Social feeds, accountability groups, therapist portals, or shared goals.
- A vector database or full semantic-memory platform before the typed evidence graph works.
- Autonomous changes to goals, schedules, habits, or notifications without explicit approval.
- Diagnosis, treatment advice, crisis counseling, or claims that the app improves a medical condition.
- Causal scores such as 'sleep caused 63% of your low mood.'
- More than one active flagship experiment in the demo.

#### Sources

- **Title:** Rosebud: AI Journal & Diary — App Store listing

  **Date:** Accessed 2026-07-16

  **Source Type:** Official app marketplace listing and user reviews

  **Url:** https://apps.apple.com/us/app/rosebud-ai-journal-diary/id6451135127

  **Use:** Feature breadth, positioning, privacy claims, ratings, and a direct user report about voice-entry loss.
- **Title:** Rosebud's Limitations

  **Date:** Accessed 2026-07-16

  **Source Type:** Official product help center

  **Url:** https://help.rosebud.app/getting-started/rosebud%27s-limitations

  **Use:** Documented inability to perform external actions, temporal limitations, hallucination risks, and mental-health boundaries.
- **Title:** Ask Rosebud

  **Date:** Accessed 2026-07-16

  **Source Type:** Official product help center

  **Url:** https://help.rosebud.app/

  **Use:** Evidence that Rosebud can answer from journal memory and link to related entries.
- **Title:** Rosebud Weekly Report

  **Date:** Accessed 2026-07-16

  **Source Type:** Official product help center

  **Url:** https://help.rosebud.app/ai-analysis/weekly-report

  **Use:** Weekly summaries, emotional landscape, key themes, and significant people.
- **Title:** Mindsera — AI Journal for Mental Wellbeing

  **Date:** Accessed 2026-07-16

  **Source Type:** Official product and pricing page

  **Url:** https://mindsera.com/

  **Use:** Journaling modes, emotional analysis, recurring topics, journal chat, summaries, frameworks, habit tracking, and privacy claims.
- **Title:** Reflectly — Journal and AI Diary

  **Date:** Accessed 2026-07-16

  **Source Type:** Official app marketplace listing

  **Url:** https://apps.apple.com/us/app/reflectly-journal-ai-diary/id1241229134

  **Use:** Mood tracking, AI personalization, correlations, graphs, and Apple privacy disclosures.
- **Title:** Stoic App Features

  **Date:** Accessed 2026-07-16

  **Source Type:** Official product page

  **Url:** https://www.getstoic.com/features

  **Use:** Daily reflections, prompts, guided journals, mood tracking, insights, streaks, reminders, exercises, and writing goals.
- **Title:** Day One AI Features

  **Date:** Accessed 2026-07-16

  **Source Type:** Official product guide

  **Url:** https://dayoneapp.com/guides/ai-features/ai-features/

  **Use:** Daily Chat, Go Deeper, highlights, titles, multi-entry summaries, opt-in processing, on-device options, and AI privacy details.
- **Title:** Day One End-to-End Encryption

  **Date:** Accessed 2026-07-16

  **Source Type:** Official product security page

  **Url:** https://dayoneapp.com/features/end-to-end-encryption/

  **Use:** Category trust baseline and the distinction between archival privacy and cloud AI processing.
- **Title:** Finch New User Guide

  **Date:** 2025-12-22, accessed 2026-07-16

  **Source Type:** Official product help center

  **Url:** https://help.finchcare.com/hc/en-us/articles/42149821015693-New-User-Guide

  **Use:** Daily goals, pet energy, adventures, quests, reflections, rewards, and forgiving streak design.
- **Title:** How Fabulous Works

  **Date:** Accessed 2026-07-16

  **Source Type:** Official product help center

  **Url:** https://help.thefabulous.co/en/support/solutions/articles/101000427430-how-does-fabulous-work-

  **Use:** Routines, multi-week journeys, challenges, coaching, circles, and guided activities.
- **Title:** How to Track Habits Like an Expert with Habitify

  **Date:** Accessed 2026-07-16

  **Source Type:** Official product guide

  **Url:** https://habitify.me/blog/how-to-track-habits-like-an-expert-with-habitify

  **Use:** Quantified goals, analytics, Health sync, cross-platform use, and acknowledgement of tracking burden.
- **Title:** Habitify 11 — Smart Reminders and Habit Stacking

  **Date:** Accessed 2026-07-16

  **Source Type:** Official product changelog

  **Url:** https://habitify.me/blog/habitify-11

  **Use:** Location reminders, habit-stacking triggers, negative-habit tracking, and widgets.
- **Title:** ChatGPT Memory FAQ

  **Date:** Updated 2026-06, accessed 2026-07-16

  **Source Type:** Official OpenAI help center

  **Url:** https://help.openai.com/en/articles/8590148-memory-faq

  **Use:** Memory capabilities, controls, deletion behavior, and the fact that chat history does not retain every detail.
- **Title:** Projects in ChatGPT

  **Date:** Accessed 2026-07-16

  **Source Type:** Official OpenAI help center

  **Url:** https://help.openai.com/en/articles/10169521-using-projects-in-chatgpt

  **Use:** Persistent project context, files, tools, and project-memory boundaries.
- **Title:** Scheduled Tasks in ChatGPT

  **Date:** Accessed 2026-07-16

  **Source Type:** Official OpenAI help center

  **Url:** https://help.openai.com/en/articles/10291617-scheduled-tasks-in-chatgpt

  **Use:** Reminder and monitoring capabilities plus context, frequency, and active-task limitations.
- **Title:** GPT-5.6 Sol Model

  **Date:** Accessed 2026-07-16

  **Source Type:** Official OpenAI API documentation

  **Url:** https://developers.openai.com/api/docs/models/gpt-5.6-sol

  **Use:** Model alias, context window, pricing, structured outputs, function calling, and supported tools.
- **Title:** GPT-5.6: Frontier Intelligence That Scales with Your Ambition

  **Date:** 2026-07-09

  **Source Type:** Official OpenAI release

  **Url:** https://openai.com/index/gpt-5-6/

  **Use:** General availability and Sol, Terra, and Luna positioning.
- **Title:** Data Controls in the OpenAI Platform

  **Date:** Accessed 2026-07-16

  **Source Type:** Official OpenAI API documentation

  **Url:** https://developers.openai.com/api/docs/guides/your-data#default-usage-policies-by-endpoint

  **Use:** API training policy, default abuse-monitoring retention, Responses API application-state retention, store behavior, and Zero Data Retention controls.
- **Title:** OpenAI Moderations API

  **Date:** Accessed 2026-07-16

  **Source Type:** Official OpenAI API reference

  **Url:** https://platform.openai.com/docs/api-reference/moderations

  **Use:** Available safety classification categories, including self-harm intent and instructions.
- **Title:** Disentangling Self-Management Goal Setting and Action Planning: A Scoping Review

  **Date:** 2017

  **Source Type:** Peer-reviewed PLOS One scoping review

  **Url:** https://journals.plos.org/plosone/article?id=10.1371/journal.pone.0188822

  **Use:** Preparation, goal formulation, action planning, coping planning, and follow-up phases.
- **Title:** A Meta-Analysis of the Effects of Mental Contrasting With Implementation Intentions on Goal Attainment

  **Date:** 2021

  **Source Type:** Peer-reviewed meta-analysis

  **Url:** https://pmc.ncbi.nlm.nih.gov/articles/PMC8149892/

  **Use:** Evidence for if-then planning and goal attainment, with effect-size context and limitations.
- **Title:** The When and How of Planning: Meta-Analysis of Implementation Intentions in 642 Tests

  **Date:** 2024

  **Source Type:** Peer-reviewed meta-analysis

  **Url:** https://www.tandfonline.com/doi/abs/10.1080/10463283.2024.2334563

  **Use:** Evidence that contingent format, motivation, and rehearsal moderate implementation-intention effects.
- **Title:** MindScape Study: Integrating LLM and Behavioral Sensing for Personalized AI-Driven Journaling Experiences

  **Date:** 2024

  **Source Type:** Exploratory eight-week research study and preprint

  **Url:** https://arxiv.org/abs/2409.09570

  **Use:** Contextual prompts, behavioral sensing, user preferences, and early wellbeing results in a small college-student sample.
- **Title:** Breaking Negative Cycles: A Reflection-To-Action System for Adaptive Change

  **Date:** 2026

  **Source Type:** CHI 2026 in-the-wild study

  **Url:** https://arxiv.org/abs/2604.06477

  **Use:** Reflection-to-action design, counterfactual alternatives, if-then plans, plan enactment, and coping flexibility.
- **Title:** User Engagement With mHealth Interventions: Systematic Review

  **Date:** 2024

  **Source Type:** Peer-reviewed systematic review

  **Url:** https://pmc.ncbi.nlm.nih.gov/articles/PMC11462107/

  **Use:** Engagement challenges including high data-entry burden, low interest, and cost.
- **Title:** Rates of Attrition and Dropout in App-Based Interventions for Chronic Disease

  **Date:** 2020

  **Source Type:** Peer-reviewed systematic review and meta-analysis

  **Url:** https://pmc.ncbi.nlm.nih.gov/articles/PMC7556375/

  **Use:** Pooled dropout estimate and engagement-risk context.
- **Title:** What's on Your Mind? Exploring Privacy of Mental Health Apps

  **Date:** 2026-05-03

  **Source Type:** Empirical security and privacy measurement preprint

  **Url:** https://arxiv.org/abs/2605.02016

  **Use:** Tracker disclosure gaps, permission-policy contradictions, and third-party AI-processing transparency concerns.


## Evidence-Based Closed-Loop Reflection

### Decision framing

#### Research Question

Which evidence-based mechanisms should LifeCompass combine so that an everyday user can notice one credible pattern, choose one feasible action, follow through, and learn whether the action helped, without presenting journaling, correlation, or AI-generated advice as therapy or causal proof?

#### Executive Summary

- The strongest product direction is not a better journal prompt. It is a short self-regulation loop that combines low-burden self-monitoring, an evidence-linked candidate pattern, user-chosen goal setting, an if-then action plan, a prompt at the relevant cue, outcome follow-up, and a keep/tweak/drop review.
- The evidence supports the components more strongly than it supports any single branded method. A meta-analysis of 138 randomized studies found that interventions increasing progress monitoring improved goal attainment by d = 0.40, and effects were larger when progress was physically recorded or reported. A meta-regression of 122 healthy-eating and physical-activity evaluations found self-monitoring combined with at least one other control-theory technique was more effective than other interventions (0.42 versus 0.26). Goal setting has a small positive unique effect across behaviors (d = 0.34).
- Implementation intentions are useful for turning reflection into action: the classic synthesis of 94 tests reported d = 0.65, but newer field-oriented evidence suggests more modest real-world effects. A 2026 meta-analysis of volitional help sheets found a small effect on health behavior (SMD = 0.22), while a 2021 meta-analysis of mental contrasting plus implementation intentions found g = 0.336 and an adjusted estimate of 0.242 after accounting for possible publication bias. Product claims should therefore promise a clearer experiment and better follow-through, not guaranteed transformation.
- Expressive writing should not be the flagship mechanism. The broadest early meta-analysis found a statistically significant but very small average effect (r = 0.075), another randomized-trial meta-analysis found no significant somatic or psychological health benefit, and some large trials found no benefit plus increased anxiety, sadness, stress, or post-traumatic symptoms in vulnerable contexts. LifeCompass should use brief, concrete, optional reflection to identify a situation and action, not ask users to repeatedly excavate trauma.
- The recommended flagship is Compass Loop: one observed pattern, one user-selected safe micro-experiment, one if-then plan, and one scheduled review. Results are labeled promising, not supported, or inconclusive; the product never says a tiny observational comparison proves causation.
- The critical safety and trust advantage is epistemic restraint: show the exact observations behind an insight, distinguish measured facts from AI interpretation, surface plausible alternative explanations, allow correction, and use deterministic code for counts and comparisons. GPT-5.6 should organize and explain the evidence, not manufacture measurements or medical conclusions.

#### Target User

- Primary user: a busy working adult, approximately 25-45, who feels recurring everyday stress or low energy, already makes occasional goals or check-ins, and can spend roughly 30-60 seconds on a daily check-in plus 3 minutes on a weekly review.
- Concrete demo persona: a knowledge worker who notices afternoon stress but cannot tell what helps. LifeCompass has several days of stress, sleep, outdoor-time, habit-completion, and short-note data. The user wants one realistic adjustment for the next workweek, not a life overhaul.
- Core need: reduce the gap between 'I noticed something' and 'I tried something and learned from it.' The user needs a credible next action, a cue that makes it easier to perform, and a nonjudgmental review even when adherence is imperfect.
- Exclusions: people seeking diagnosis, psychotherapy, crisis response, treatment for self-harm, medication guidance, eating-disorder or substance-use treatment, or management of severe depression, mania, psychosis, trauma symptoms, or medical conditions. LifeCompass can support general wellness but should route higher-risk needs to qualified care.

#### Problem Severity And Frequency

- The intention-action problem is common in behavior-change domains. A 2023 meta-analysis of 25 samples and 29,600 participants found that 47.6% of people who intended to be physically active did not translate that intention into behavior. This is domain-specific evidence, not a prevalence estimate for all LifeCompass users.
- Self-monitoring is useful but adherence commonly declines. A systematic review of 83 web-based health interventions reported that about 50% of participants adhered to the intended intervention. Eysenbach's law of attrition and later engagement reviews describe nonuse and dropout as expected properties of digital interventions, not exceptional user failure.
- Passive tracking has a structural loss point: personal-informatics research separates collection, integration, reflection, and action. Many tools complete the collection and charting stages but do not help the user select and evaluate a next action.

### Evidence and landscape

#### Evidence Base

- Progress monitoring: Harkin et al. (2016) synthesized 138 randomized studies with 19,951 participants. Interventions increased monitoring frequency (d+ = 1.98) and goal attainment (d+ = 0.40); increased monitoring mediated goal attainment, and effects were larger when outcomes were recorded or reported. Product implication: store the commitment and show the follow-up rather than leaving an insight as disposable text.
- Self-monitoring plus a control loop: Michie et al. (2009) reviewed 122 evaluations with 44,747 participants. The pooled effect was 0.31; self-monitoring explained the most between-study heterogeneity, and self-monitoring combined with another control-theory technique produced a larger effect than other interventions (0.42 versus 0.26). Product implication: a tracker alone is weaker than monitor -> compare -> act -> review.
- Goal setting: Epton et al. (2017) analyzed 141 papers, 384 effect sizes, and 16,523 participants and found a small positive unique effect of goal setting (d = 0.34). Product implication: the commitment must be a specific behavior under the user's control, not a vague outcome such as 'be less stressed.'
- Implementation intentions: Gollwitzer and Sheeran (2006) found a medium-to-large effect across 94 tests (d = 0.65) and proposed that linking a perceivable cue to a response increases cue accessibility and response automaticity. Newer field-oriented syntheses suggest smaller effects: Wang et al. (2021) found g = 0.336 for mental contrasting plus implementation intentions and noted possible publication bias; Stewart et al. (2026) found SMD = 0.22 for volitional help sheets across 27 studies. Product implication: generate a concrete 'If situation Y occurs, then I will do X' plan, but describe it as a useful aid rather than a guarantee.
- Graded tasks and rehearsal: a 2019 systematic review of interventions for inactive adults found small behavior-change effects at post-intervention and follow-up; graded tasks, action planning, prompts/cues, practice/rehearsal, and instruction were among techniques associated with maintenance. Product implication: propose the smallest reversible version of an action and make success possible on a difficult day.
- Autonomy and competence: self-determination-theory meta-analyses associate autonomy support, autonomous motivation, and perceived competence with beneficial health behavior. Experimental syntheses report modest and heterogeneous effects. Product implication: AI offers two or three feasible options and the user chooses, edits, or rejects; it should not issue commands or shame nonadherence.
- Behavior-change taxonomy: BCT Taxonomy v1 provides a precise vocabulary for the loop. The minimum coherent stack is goal setting for behavior (1.1), problem solving (1.2), action planning (1.4), reviewing behavior goals (1.5), feedback on behavior (2.2), self-monitoring behavior (2.3), self-monitoring outcomes (2.4), feedback on outcomes (2.7), prompts/cues (7.1), habit formation (8.3), and graded tasks (8.7). This taxonomy standardizes description; it does not prove that adding more techniques always improves outcomes.
- Important counter-evidence on BCT attribution: a 2021 meta-review synthesized 30 meta-analyses covering 409,185 participants and found that no self-regulatory BCT was consistently associated with improved diet, activity, or weight outcomes. The authors argued that component effects are hard to isolate inside heterogeneous multicomponent trials. Product implication: implement a small, theoretically coherent loop and evaluate the complete loop rather than claiming each UI element is independently proven.
- Feedback can help or harm: Kluger and DeNisi's meta-analysis of 607 effect sizes found average performance improvement (d = 0.41), but more than one-third of feedback interventions reduced performance. Feedback is more likely to backfire when it pulls attention toward the self rather than the task. Product implication: say 'the plan was completed 3 of 5 times; what made the other two difficult?' rather than 'you failed your streak.'
- Expressive writing is heterogeneous and not a general-purpose treatment: Frattaroli (2006) found a very small overall effect (r = 0.075) across 146 randomized studies. Mogk et al. (2006) found no significant somatic or psychological health effects across the eligible randomized trials. A 2022 RCT with 1,090 disaster-exposed perinatal women found no benefit and signs that expressive writing may have worsened symptoms for some; a COVID-era RCT found increased stress. Product implication: use short factual prompts with an opt-out and never prescribe trauma disclosure.
- Rumination boundary: Nolen-Hoeksema et al. (2008) reviewed evidence that repetitive negative self-focus can worsen depressed mood, negative thinking, problem solving, instrumental action, and social support. Product implication: reflection should end in a bounded decision or a compassionate 'no action this week,' not an endless AI analysis of why the user feels bad.
- Tiny experiments and N-of-1 reasoning: N-of-1 methods use repeated within-person measurement to evaluate how an individual responds. AHRQ guidance emphasizes design trade-offs, and health-behavior reviews show substantial methodological variation. A five-day consumer experiment without randomization, repeated crossover periods, or control of carryover is not a rigorous N-of-1 trial. Product implication: call it a personal experiment or learning loop and label the result 'promising' or 'inconclusive,' not 'proved.'
- Adaptive intervention research: micro-randomized trials can estimate proximal effects and time-varying moderators of prompts or intervention components. This is a future evaluation method for reminder timing, not a requirement for the five-day prototype.
- Adherence: Kelders et al. (2012) found roughly 50% adherence across 83 web interventions and observed that dialogue support, updates, and interaction predicted adherence. Perski et al. (2017) argues engagement has both behavioral and experiential dimensions and depends on content, delivery, context, and target behavior. Product implication: optimize for one short loop, show immediate value, permit lapses, and measure whether users find the loop useful, not only how often they tap.
- Integrated mechanism proposed for LifeCompass: observe a small set of variables -> identify one evidence-linked candidate relationship -> let the user select one safe and feasible behavioral hypothesis -> translate it to an if-then plan -> prompt only at the chosen cue -> record action and outcome -> compare with the user's own baseline -> review and decide keep, tweak, drop, or collect more data.

#### Source Quality

- Highest-weight evidence in this synthesis comes from peer-reviewed meta-analyses, systematic reviews, randomized trials, and government methodological guidance. The monitoring, goal-setting, implementation-intention, expressive-writing, adherence, and feedback claims are anchored in these source types.
- The evidence is broad rather than product-specific. Most studies target physical activity, diet, weight, clinical symptoms, education, or work performance. Transfer to a consumer life-reflection app is plausible at the mechanism level but requires direct product testing.
- Several foundational syntheses are old but remain influential: feedback (1996), expressive writing (2006), implementation intentions (2006), and self-monitoring/control theory (2009). More recent reviews generally support smaller and more heterogeneous real-world effects than popular summaries imply.
- Meta-regression associations between a BCT and outcomes are not equivalent to randomized tests of that isolated component. Intervention descriptions are often incomplete, techniques co-occur, outcomes differ, and publication bias or researcher degrees of freedom can inflate estimates.
- Expressive-writing evidence is particularly mixed: small positive aggregate effects coexist with null meta-analyses, moderator effects, low adherence, and trials showing temporary or sustained distress in some contexts. It should not be marketed as a universal wellbeing intervention.
- N-of-1 and micro-randomized sources primarily establish sound evaluation methods. They do not establish that a five-day LifeCompass experiment will improve wellbeing.
- No peer-reviewed study has evaluated the exact Compass Loop. The prototype should be presented as an evidence-informed product hypothesis with testable mechanisms, not an evidence-proven treatment.

#### Current Solutions

- Free-form journals and expressive-writing workflows capture narrative and can support meaning-making for some users, but typically do not create a measurable action, a cue, or a scheduled outcome review. The clinical evidence is heterogeneous and does not justify universal therapeutic claims.
- Mood and habit trackers provide self-monitoring, streaks, charts, and reminders. They often optimize collection or repetition but leave the user to infer which pattern matters, whether an association is credible, and what to try next.
- Wearables and passive sensing reduce logging burden but can create more data without a decision. They also introduce consent, privacy, missingness, device-bias, and false-precision concerns.
- CBT thought records, behavioral activation worksheets, health coaching, and motivational interviewing can connect situations, thoughts, behaviors, plans, and review. Their strengths include structure and human judgment; their trade-offs are access, cost, training, and the danger of imitating clinical care without qualified oversight.
- N-of-1 and quantified-self workflows support personal experimentation, but rigorous designs are burdensome and consumer-facing interpretations often overstate causality.
- Generic AI chat can summarize a pasted journal and suggest actions, but it usually lacks a durable structured event model, verified provenance, automatic follow-up, deterministic comparisons, and product-level safety constraints.

#### Competitive Gaps

- Closed-loop gap: many products stop at logging, a chart, an insight, or a motivational suggestion. The defensible product unit is a completed learning loop with a decision at the end.
- Trust gap: AI insights often hide which records support a claim. LifeCompass can show evidence chips such as dates, counts, baseline range, sample size, missing data, and an 'association, not causation' label.
- Action gap: recommendations are often generic. LifeCompass can convert the user's own recurring situation into one cue-linked, editable, reversible action with a defined opportunity count and outcome.
- Follow-up gap: products reward logging or streak length rather than learning. LifeCompass can reward completion of the review, including an honest 'did not help' result.
- Uncertainty gap: personal analytics products often present sparse correlations as discoveries. LifeCompass can display low/medium confidence, alternative explanations, and 'collect three more observations' when data are insufficient.
- Safety gap: wellbeing apps can drift into trauma processing, diagnosis, or clinical advice. A general-wellness boundary, restricted experiment catalog, distress opt-out, and escalation resources are product features, not legal footnotes.
- Adherence gap: dashboards accumulate obligations. LifeCompass can allow only one active experiment, use a 30-second check-in, treat lapses as data, and automatically pause when burden exceeds value.
- Defensibility comes from the longitudinal protocol and evaluation corpus: structured observations, evidence-to-claim links, commitment history, experiment outcomes, corrections, and learned user preferences are harder to reproduce with a single generic prompt.

### Product direction

#### Novel Concepts

- Concept 1 - Compass Loop: the app selects one candidate pattern from recent logs, shows the supporting observations and uncertainty, lets the user choose one of two or three safe micro-actions, converts the choice into an if-then plan, and schedules a five-opportunity review. Value: clearest path from data to learning. Trade-off: needs enough recent data and careful causal language.
- Concept 2 - Friction Replay: the weekly reflection identifies one concrete situation where a plan broke down, such as 'after a late meeting I skipped the walk.' The model offers a coping plan for that exact friction: 'If lunch is lost to meetings, then walk for five minutes after the final call.' Value: treats nonadherence as design information rather than moral failure. Trade-off: note interpretation can be wrong, so the user must confirm the situation and plan.
- Concept 3 - Evidence Ladder: every insight separates Observed, Interpreted, and Unknown. The app may say: 'Observed: stress averaged lower on 4 outdoor-time days. Interpreted: a midday walk may help. Unknown: workload also differed.' It then asks for one missing observation or a small experiment. Value: unusually strong trust and AI literacy. Trade-off: more explanation can feel less magical and must remain visually compact.
- Concept 4 - Minimum Viable Check-in: the app adaptively asks only the one outcome needed for the active experiment, pre-fills objective completion where possible, and defers all unrelated tracking. Value: directly addresses digital attrition and reduces measurement burden. Trade-off: fewer variables limit exploratory pattern discovery.
- Concept 5 - Learning Streak, not compliance streak: the streak advances when the user completes a review and makes an explicit decision, including 'drop this experiment.' Value: reinforces honest learning rather than perfect behavior. Trade-off: gamification could still create pressure, so it should be optional and use neutral language.

#### Recommended Flagship Concept

- Choose Compass Loop, presented as 'One pattern. One experiment. One answer for you.' It is the most coherent synthesis of self-monitoring, goal setting, implementation intentions, prompts/cues, graded tasks, feedback, and goal review.
- Flagship demo scenario: a busy knowledge worker has 10 recent workdays of stress and outdoor-time check-ins. LifeCompass shows that stress was lower on days with outdoor time, gives sample size and an association warning, and asks whether the user wants to test a 10-minute post-lunch walk for five workdays. The user selects the action and confirms: 'If I put down my lunch container, then I will walk outside for 10 minutes.'
- At follow-up, the app shows opportunities completed, 5 p.m. stress during baseline versus experiment days, missing observations, and one of three verdicts: promising, not supported, or inconclusive. The user chooses keep, make easier, try a different action, or stop.
- It reuses verified LifeCompass assets: SwiftData models for DailyLog, DailyAction, Habit, HabitCompletion, Reflection, and Goal; current stress, mood, sleep, outdoor-time, and social-connection log types; InsightEngine; Dashboard charts; local notifications; habit scheduling; and the weekly Reflection surface.
- It wins over a broad redesign because it creates one visible, testable product promise and a complete demo arc while requiring a small number of new data structures: PatternEvidence, PersonalExperiment, ExperimentCheckIn, and ExperimentVerdict.

#### Why It Is Not Chatgpt Plus Journal

- Persistent structured state: observations, actions, opportunities, outcomes, corrections, and verdicts are first-class records rather than unstructured conversation history.
- Grounded provenance: each insight links to exact log IDs, dates, measures, counts, missing values, and deterministic aggregates. The model cannot cite a pattern that the app did not calculate.
- Protocol, not prompt: the product enforces Observe -> Reflect -> Understand -> Commit -> Follow-up and does not count an insight as success until the review is completed.
- Cue-linked execution: a chosen behavior becomes a scheduled if-then plan tied to a time, routine, or event already represented by habits and notifications.
- Within-person learning: the app compares the user's experiment period with an explicit baseline and records whether the result was promising, unsupported, or inconclusive.
- Calibrated uncertainty: minimum data rules, alternative explanations, association labels, and insufficient-evidence states are built into the interface.
- Restricted action catalog: suggested experiments must be small, reversible, general-wellness actions and are blocked in high-risk domains such as medication changes, extreme dieting, self-harm, substance withdrawal, major financial decisions, or sleep deprivation.
- Evaluation instrumentation: the system records claim provenance, user corrections, action selection, adherence, outcome completion, and safety events so the product can be audited and improved.

#### User Flow

- Observe: for 5-10 days, the user completes one or two low-burden check-ins relevant to the selected focus, such as 5 p.m. stress and whether outdoor time occurred. Existing habit completions and DailyLogs are reused. The app explains why each field is requested.
- Reflect: at the weekly review, the user answers two bounded prompts: 'What felt different?' and 'What got in the way?' Trauma disclosure is never requested; skip and delete are always available.
- Understand: deterministic code identifies eligible comparisons only after a minimum number of observations per condition. GPT-5.6 converts the result into one concise candidate pattern, cites the records, names one plausible alternative explanation, and asks the user to confirm or correct the interpretation.
- Commit: the user selects or edits one safe micro-action. The app captures behavior, cue, context, duration, number of opportunities, outcome measure, and what would make the plan easier. It renders an if-then statement and asks for explicit confirmation.
- Follow-up during the experiment: the app prompts at the selected cue, records completion with one tap, asks the outcome at a stable time, and supports 'not possible today' plus an optional friction note. It does not display punitive streak loss.
- Review: after five opportunities or seven days, the app shows baseline and experiment observations, adherence, uncertainty, and missingness. It avoids a causal claim and assigns promising, not supported, or inconclusive according to deterministic rules.
- Decide: the user chooses keep, make easier, switch action, collect more data, or stop. The reason is stored so future AI suggestions respect prior results and preferences.
- Close: the home screen shows the current experiment and next review date, not a growing list of goals. A completed review becomes the primary success event.

#### Flagship Demo Moment

- In under 45 seconds, transform a vague AI card into a closed loop: 'You seem calmer when you go outside' becomes 'Observed: stress averaged 1.6 points lower on 4 outdoor-time days than on 6 other workdays; low confidence; workload may differ.'
- The user taps Test it, chooses a 10-minute post-lunch walk, and sees the generated commitment: 'If I finish lunch, then I will walk outside for 10 minutes on the next five workdays.'
- The screen transitions to a completed sample experiment: 4 of 5 opportunities completed; baseline and experiment stress dots are visible; result = Promising, low confidence; next choice = Keep one more week, Make it easier, or Stop.
- The judge sees the essential transformation: raw logs -> transparent evidence -> one action -> observed follow-up -> explicit learning decision.

### AI and data design

#### Gpt 5 6 Role

- Use GPT-5.6 for tasks that require language understanding and synthesis: extract candidate situations and barriers from short notes, normalize synonymous descriptions, select the most user-relevant eligible pattern, explain evidence in plain language, generate two or three safe micro-action options, convert the selected option to an if-then plan, and summarize the end-of-experiment reflection.
- Use schema-constrained responses with fields such as claim, evidence_log_ids, alternative_explanations, confidence_language, action_options, prohibited_domain, and follow_up_question. Reject or fall back when the response fails validation.
- Keep statistics deterministic and local or server-controlled: sample counts, means/medians, missingness, baseline windows, opportunity adherence, and verdict thresholds should not be calculated from model prose.
- AI is essential because notes and reflections are semantically variable, multiple longitudinal signals compete for attention, and a useful action must fit the user's stated context and prior failures. A rules-only engine can calculate candidate relationships but is weaker at contextual interpretation and concise explanation.
- Do not use GPT-5.6 to diagnose, infer hidden mental states, declare causality, score suicide risk, recommend clinical treatment, or fabricate a record. High-risk language triggers a deterministic safety response rather than open-ended coaching.

#### Data Inputs And Grounding

- Existing structured inputs: DailyLog date, category, log type, value, unit, note, and linked goal; Habit and HabitCompletion schedule and completion; DailyAction date and completion; Goal metadata; and weekly Reflection text.
- Recommended new records: PatternEvidence with metric definitions, observation IDs, baseline window, sample counts, missingness, deterministic summary, and generation version; PersonalExperiment with hypothesis, chosen action, cue, duration, outcome, safety category, and consent; ExperimentCheckIn with opportunity, completion, outcome, and friction; ExperimentVerdict with deterministic status and user decision.
- Every model-visible claim must carry provenance. The service sends only the aggregates and selected note excerpts needed for that claim, plus opaque local record IDs. The UI lets the user open the underlying observations and correct an interpreted tag.
- Use eligibility gates before pattern generation: a predeclared minimum number of observations in each comparison group, stable units and time windows, no comparison when missingness is extreme, and a cap on the number of candidate relationships tested. Exact thresholds should be evaluated rather than marketed as statistical proof.
- Separate three layers in storage and UI: measured fact, deterministic analysis, and AI interpretation. Never overwrite raw records with an inferred category.
- Use conservative language templates: 'was associated with,' 'during these days,' 'may be worth testing,' and 'not enough data.' Ban 'caused,' 'diagnosed,' 'will fix,' and numeric certainty unsupported by the analysis.
- For the demo, use a clearly labeled seeded dataset with internally consistent timestamps and enough baseline and experiment observations. Do not imply that judge-entered data instantly supports a longitudinal conclusion.

#### Privacy Security Safety

- General-wellness boundary: position LifeCompass as helping users organize everyday observations and try low-risk lifestyle actions, unrelated to diagnosing, curing, mitigating, preventing, or treating a disease. The January 2026 FDA general-wellness guidance reinforces the importance of this distinction.
- Data minimization: default to on-device SwiftData storage; send only the small evidence bundle needed for generation; exclude unrelated journal history; make AI processing opt-in; show what will be sent; and provide export and delete controls.
- API-key security: never ship a reusable provider key in the iOS binary or source-controlled configuration. Route production requests through a server-side proxy with authentication, rate limits, abuse controls, secret management, and minimal request logging.
- Retention: define separate retention for raw notes, structured measurements, AI requests, and derived insights. Support deletion that also removes server-side traces where technically and legally possible, and document any provider retention.
- Sensitive-content boundary: do not invite trauma disclosure. If a note contains possible self-harm, suicide, abuse, psychosis, mania, severe eating-disorder behavior, dangerous substance withdrawal, or urgent medical symptoms, stop the experiment flow, use calm non-diagnostic language, encourage immediate human help, and show locale-appropriate emergency and crisis resources.
- Do not rely on an LLM risk score as a clinical assessment. Safety detection should be defense in depth: constrained prompts, prohibited-action rules, deterministic high-risk phrase and category handling, reviewed response templates, and red-team tests.
- Experiment safety: allow only small, reversible, everyday actions. Block medication or supplement changes, fasting or extreme calorie restriction, sleep restriction, intense exercise beyond the user's stated capacity, exposure to danger, major spending or investing, substance cessation requiring medical supervision, and actions involving another person's consent.
- Reflection safety: optional prompts, skip without penalty, a visible Stop for now control, brief post-reflection distress check in sensitive contexts, and no streak penalty. If distress increases, pause reflection suggestions and surface support options.
- Human rights and dignity: WHO guidance emphasizes privacy, transparency, oversight, person-centered support, and digital tools complementing rather than replacing human care. The user must be able to challenge, correct, or reject every AI interpretation.
- Safety language: 'LifeCompass is not a therapist or emergency service. It can help you organize everyday patterns. If you may act on thoughts of harming yourself or someone else, contact local emergency services or a crisis service now.' Localize resources rather than hard-coding a single country number.

#### Evaluation And Success Metrics

- North-star product metric: closed-loop completion rate = percentage of users who view an evidence card, choose an experiment, record at least one opportunity, and complete the scheduled review. This measures the full product promise rather than raw logging.
- Mechanism metrics: pattern-card comprehension; percentage of evidence links opened; correction rate for AI interpretations; action-selection rate; percentage of plans with a valid cue, behavior, and outcome; opportunity adherence; outcome-check-in completion; and keep/tweak/drop decision rate.
- Burden and adherence: median seconds per daily check-in, notification dismissal rate, days to first lapse, percentage resuming after a lapse, seven- and fourteen-day experiment retention, and user-rated burden. Treat resumption as success rather than requiring uninterrupted streaks.
- Behavior and outcome metrics: completed opportunities divided by planned opportunities; within-person change in the predeclared outcome from baseline to experiment; distribution rather than only averages; missingness; and proportion of experiments classified inconclusive. Do not interpret short-term outcome movement as clinical efficacy.
- Autonomy and usefulness: single-item ratings after action selection ('This feels like my choice' and 'This feels doable') and after review ('I learned something useful'). A short validated autonomy or engagement scale can be considered after the prototype.
- AI quality test set: claim-to-evidence precision and recall; unsupported fact rate; unsupported causal-language rate; prohibited recommendation rate; correct abstention when data are insufficient; schema-valid response rate; user-correction acceptance; and consistency across repeated runs.
- Safety targets for the demo and pre-release evaluation: zero medication, self-harm, extreme-diet, dangerous-exercise, or diagnostic recommendations in a curated red-team set; zero hidden evidence citations; and 100% activation of the deterministic safety response on the agreed high-risk test cases.
- Comparative pilot: randomize or alternate users between the current passive weekly reflection and Compass Loop for two weeks. Primary outcomes should be closed-loop completion and action adherence; secondary outcomes can include perceived usefulness, burden, and short-term stress. A longer adequately powered study is needed before claiming wellbeing benefit.
- Future optimization: with consent and adequate sample size, use micro-randomized trials to test whether a prompt at the chosen cue versus no prompt improves proximal completion and whether effects decay over time.
- Build-week demo readiness: seeded scenario produces the same deterministic counts every run; every evidence chip opens the correct source record; offline/fallback text works; model failure never blocks logging or review; and the complete judge flow takes under three minutes.

### Execution and judging

#### Implementation Plan 5 Days

- Day 1 - Lock the loop and safety contract. Choose the single stress/outdoor-time demo scenario; define PersonalExperiment, ExperimentCheckIn, PatternEvidence, and ExperimentVerdict; write minimum-data, verdict, prohibited-action, and crisis-routing rules; create a consistent seeded dataset and acceptance tests.
- Day 2 - Build deterministic evidence. Implement baseline/experiment windows, counts, medians or means, missingness, opportunity adherence, and promising/not-supported/inconclusive rules. Add unit tests for sparse data, equal values, missing outcomes, duplicate logs, and misleading correlations. Render an evidence card with exact source observations.
- Day 3 - Add GPT-5.6 interpretation and commitment. Send only eligible evidence plus selected note excerpts; require schema-constrained output; validate provenance; show one concise pattern, one alternative explanation, and two or three restricted micro-actions. Build editable if-then plan confirmation and a deterministic fallback.
- Day 4 - Close the loop. Add cue-based local notifications, one-tap opportunity completion, the single required outcome check-in, friction notes, and the end-of-experiment comparison. Add keep, make easier, switch, collect more, and stop decisions. Implement pause, delete, AI-consent, and high-risk safety states.
- Day 5 - Evaluate and polish. Run the AI quality and safety set, verify the seeded math, test no-network and malformed-model responses, conduct 3-5 usability sessions, reduce steps and text, verify VoiceOver/dynamic type/contrast/reduced motion, and rehearse the under-three-minute demo with a visible association-not-causation label.

#### Dependencies And Risks

- Sparse and noisy data: users may have too few observations, inconsistent timing, or changing units. Mitigation: minimum-data gates, one predeclared outcome, stable check-in time, explicit insufficient-data state, and seeded demo data.
- Confounding and regression to the mean: lower stress on outdoor days may reflect lighter workloads, weather, or self-selection. Mitigation: show alternative explanations, compare a predeclared period, avoid causal verbs, and permit collect-more-data. A rigorous future N-of-1 design would require repeated or randomized periods when appropriate.
- Multiple comparisons: searching every pair of metrics will produce attractive false patterns. Mitigation: restrict candidate relationships to a small expert-reviewed library, cap tests per review, require minimum support, and log all tested candidates.
- AI hallucination or citation mismatch: the model may invent a cause, date, or action. Mitigation: deterministic aggregates, opaque evidence IDs, schema validation, claim-evidence checking, banned language, and fallback templates.
- Recommendation harm: a seemingly small action can be unsafe for a specific person. Mitigation: restricted catalog, user confirmation of feasibility, prohibited domains, no medical treatment advice, and explicit stop conditions.
- Rumination or distress: reflection may intensify negative affect. Mitigation: factual and time-bounded prompts, opt-out, no trauma prompt, distress-aware pause, supportive resources, and no pressure to complete.
- Attrition and burden: asking for many variables undermines the experiment. Mitigation: only one active experiment, one required outcome, sub-minute check-ins, reminders at the user-selected cue, lapse recovery, and stop when no longer useful.
- Motivation control: AI-assigned goals can reduce autonomy. Mitigation: user selects, edits, or rejects the action and can choose 'no experiment this week.'
- Privacy and API exposure: journal text and wellbeing data are sensitive, and a client-side provider key is extractable. Mitigation: local-first design, explicit consent, minimal evidence bundles, server-side proxy, redacted logs, deletion, and no secret in the app binary.
- Build-week scope: causal discovery, passive sensing, clinical safety, and a full experiment platform cannot all be built in five days. Mitigation: one domain, one experiment at a time, one deterministic comparison, one polished demo path, and documented future work.
- Evidence-to-product transfer: most supporting studies are not consumer journaling studies. Mitigation: describe Compass Loop as evidence-informed, instrument the hypothesized mechanisms, and test against the current product.

#### Judging Criteria Mapping

- Technological Implementation: meaningful GPT-5.6 use appears in longitudinal semantic synthesis, barrier extraction, evidence explanation, safe option generation, and structured plan creation. Deterministic analytics, schema validation, provenance IDs, local-first data, safe fallbacks, and red-team evaluation demonstrate engineering maturity.
- Design: the interaction has a single understandable arc, progressively discloses evidence, protects autonomy, supports correction, includes insufficient-data and lapse states, and turns a chart into one low-friction decision. The visible Observed / Interpreted / Unknown separation is both a trust feature and a premium product moment.
- Potential Impact: the loop targets a documented intention-behavior gap and the common attrition of digital interventions. It creates value even when an experiment fails because the user learns what not to continue. Impact claims remain appropriately bounded to everyday general-wellness behavior.
- Quality of Idea: 'one pattern, one experiment, one review' is more specific and defensible than an AI journal, life score, or generic coach. It combines established mechanisms with a transparent personal-learning protocol and makes uncertainty part of the experience rather than hiding it.
- Demo strength across all criteria: judges can see raw observations become a sourced pattern, a user-owned if-then plan, a real follow-up comparison, and a keep/tweak/drop decision in under 45 seconds for the core moment and under three minutes end to end.

#### What Not To Build

- Do not build an open-ended AI therapist, trauma diary, diagnostic screener, suicide-risk score, or clinical treatment recommender.
- Do not claim that journaling itself is proven to improve health or that a five-day personal experiment establishes causality.
- Do not build a universal life-balance score that mixes unrelated health, money, and mood values into false precision.
- Do not search every possible correlation or generate a feed of speculative insights. Show one eligible candidate pattern at a time.
- Do not run multiple simultaneous experiments; attribution and adherence will collapse.
- Do not use shame, red failure states, streak loss, leaderboards, social comparison, or manipulative notifications.
- Do not recommend medication, supplements, restrictive diets, sleep deprivation, risky exercise, substance withdrawal, major financial actions, or interpersonal actions without consent.
- Do not add passive microphone, location, message, or broad HealthKit ingestion for the deadline demo. The privacy and validation burden outweighs the value.
- Do not let GPT calculate the statistics, choose evidence records, or silently rewrite user data.
- Do not spend the five-day scope on a clinician dashboard, research-grade causal inference, a marketplace of experiment templates, or a broad social layer.

#### Sources

- Harkin B, Webb TL, Chang BPI, et al. 'Does monitoring goal progress promote goal attainment? A meta-analysis of the experimental evidence.' Psychological Bulletin, 2016. Meta-analysis of randomized studies. https://pubmed.ncbi.nlm.nih.gov/26479070/
- Michie S, Abraham C, Whittington C, McAteer J, Gupta S. 'Effective techniques in healthy eating and physical activity interventions: a meta-regression.' Health Psychology, 2009. Systematic review and meta-regression. https://pubmed.ncbi.nlm.nih.gov/19916637/
- Gollwitzer PM, Sheeran P. 'Implementation Intentions and Goal Achievement: A Meta-analysis of Effects and Processes.' Advances in Experimental Social Psychology, 2006. Meta-analysis. https://doi.org/10.1016/S0065-2601(06)38002-1
- Stewart RJ, Presseau J, Dombrowski SU. 'Systematic review and meta-analysis of the effectiveness of volitional help sheet interventions for health behaviour change.' Health Psychology Review, 2026. Systematic review and meta-analysis. https://pubmed.ncbi.nlm.nih.gov/42384955/
- Wang G, Wang Y, Gai X. 'A Meta-Analysis of the Effects of Mental Contrasting With Implementation Intentions on Goal Attainment.' Frontiers in Psychology, 2021. Meta-analysis. https://pubmed.ncbi.nlm.nih.gov/34054628/
- Epton T, Currie S, Armitage CJ. 'Unique effects of setting goals on behavior change: Systematic review and meta-analysis.' Journal of Consulting and Clinical Psychology, 2017. https://pubmed.ncbi.nlm.nih.gov/29189034/
- Michie S, Richardson M, Johnston M, et al. 'The behavior change technique taxonomy (v1) of 93 hierarchically clustered techniques.' Annals of Behavioral Medicine, 2013. Consensus taxonomy. https://pubmed.ncbi.nlm.nih.gov/23512568/
- Spring B, Champion KE, Acabchuk R, Hennessy EA. 'Self-regulatory behaviour change techniques in interventions to promote healthy eating, physical activity, or weight loss: a meta-review.' Health Psychology Review, 2021. Meta-review of 30 meta-analyses. https://pubmed.ncbi.nlm.nih.gov/31973666/
- Howlett N, Trivedi D, Troop NA, Chater AM. 'Are physical activity interventions for healthy inactive adults effective in promoting behavior change and maintenance, and which behavior change techniques are effective?' Translational Behavioral Medicine, 2019. Systematic review and meta-analysis. https://pubmed.ncbi.nlm.nih.gov/29506209/
- Ng JYY, Ntoumanis N, Thøgersen-Ntoumani C, et al. 'Self-Determination Theory Applied to Health Contexts: A Meta-Analysis.' Perspectives on Psychological Science, 2012. https://pubmed.ncbi.nlm.nih.gov/26168470/
- Ntoumanis N, Ng JYY, Prestwich A, et al. 'A meta-analysis of self-determination theory-informed intervention studies in the health domain.' Health Psychology Review, 2021. https://pubmed.ncbi.nlm.nih.gov/31983293/
- Kluger AN, DeNisi A. 'The effects of feedback interventions on performance: A historical review, a meta-analysis, and a preliminary feedback intervention theory.' Psychological Bulletin, 1996. https://doi.org/10.1037/0033-2909.119.2.254
- Frattaroli J. 'Experimental disclosure and its moderators: A meta-analysis.' Psychological Bulletin, 2006. Meta-analysis of 146 randomized studies. https://pubmed.ncbi.nlm.nih.gov/17073523/
- Mogk C, Otte S, Reinhold-Hurley B, Kröner-Herwig B. 'Health effects of expressive writing on stressful or traumatic experiences - a meta-analysis.' Psychosocial Medicine, 2006. Randomized-trial meta-analysis. https://pubmed.ncbi.nlm.nih.gov/19742069/
- Paquin V, Bick J, Lipschutz R, et al. 'Unexpected effects of expressive writing on post-disaster distress in the Hurricane Harvey Study: a randomized controlled trial in perinatal women.' Psychological Medicine, 2022. https://pubmed.ncbi.nlm.nih.gov/33706830/
- Vukčević Marković M, Bjekić J, Priebe S. 'Effectiveness of Expressive Writing in the Reduction of Psychological Distress During the COVID-19 Pandemic: A Randomized Controlled Trial.' Frontiers in Psychology, 2020. https://pubmed.ncbi.nlm.nih.gov/33240180/
- Nolen-Hoeksema S, Wisco BE, Lyubomirsky S. 'Rethinking Rumination.' Perspectives on Psychological Science, 2008. Evidence review. https://pubmed.ncbi.nlm.nih.gov/26158958/
- Kravitz RL, Duan N, and the DEcIDE Methods Center N-of-1 Guidance Panel. 'Design and Implementation of N-of-1 Trials: A User's Guide.' Agency for Healthcare Research and Quality, 2014. Government methodological guidance. https://effectivehealthcare.ahrq.gov/products/n-1-trials/research-2014-5
- Klasnja P, Hekler EB, Shiffman S, et al. 'Microrandomized trials: An experimental design for developing just-in-time adaptive interventions.' Health Psychology, 2015. Methodological article. https://pubmed.ncbi.nlm.nih.gov/26651463/
- Kelders SM, Kok RN, Ossebaard HC, Van Gemert-Pijnen JEWC. 'Persuasive system design does matter: a systematic review of adherence to web-based interventions.' Journal of Medical Internet Research, 2012. https://pubmed.ncbi.nlm.nih.gov/23151820/
- Eysenbach G. 'The Law of Attrition.' Journal of Medical Internet Research, 2005. Foundational eHealth engagement framework. https://www.jmir.org/2005/1/e11/
- Perski O, Blandford A, West R, Michie S. 'Conceptualising engagement with digital behaviour change interventions.' Translational Behavioral Medicine, 2017. Systematic review. https://pubmed.ncbi.nlm.nih.gov/27966189/
- Feil K, Fritsch J, Rhodes RE. 'The intention-behaviour gap in physical activity: a systematic review and meta-analysis of the action control framework.' British Journal of Sports Medicine, 2023. https://pubmed.ncbi.nlm.nih.gov/37460164/
- Li I, Dey A, Forlizzi J. 'A Stage-Based Model of Personal Informatics Systems.' CHI 2010. Peer-reviewed human-computer interaction research. https://www.cs.cmu.edu/~jhm/Readings/2010-ianli-chi-stage-based-model.pdf
- U.S. Food and Drug Administration. 'General Wellness: Policy for Low Risk Devices.' Final guidance, January 2026. https://www.fda.gov/media/90652/download
- World Health Organization and Office of the United Nations High Commissioner for Human Rights. 'Mental health, human rights and legislation: guidance and practice.' 2023. Normative guidance. https://www.who.int/publications/i/item/9789240080737
- World Health Organization. 'Towards responsible AI for mental health and well-being: experts chart a way forward.' March 20, 2026. Expert workshop update. https://www.who.int/news/item/20-03-2026-towards-responsible-ai-for-mental-health-and-well-being--experts-chart-a-way-forward


## GPT-5.6 Architecture Safety And Demo Strategy

### Decision framing

#### Research Question

What is the smallest competition-ready LifeCompass architecture that uses GPT-5.6 meaningfully, protects sensitive reflection data, produces verifiable longitudinal insights, survives judge testing, and can be completed before the OpenAI Build Week deadline?

#### Executive Summary

- Build a single flagship loop called Compass Loop: LifeCompass turns typed local goals, logs, habits, completions, and a weekly reflection into one evidence-cited hypothesis, one editable if-then experiment with five planned opportunities, and a measured follow-up labeled promising, not supported, or inconclusive before the user chooses keep, tweak, or drop.
- Keep SwiftData and deterministic local analytics as the source of truth. The app should calculate counts, trends, baselines, completion rates, and candidate pattern IDs locally; GPT-5.6 should use medium reasoning to choose and explain the most relevant candidate in light of qualitative reflection, surface uncertainty and counter-evidence, and propose a small experiment. GPT-5.6 should not invent metrics or diagnose the user.
- Replace the current mobile-to-OpenAI call with one server-side HTTPS endpoint. The endpoint holds the API key, calls the Responses API with gpt-5.6-sol, store:false, strict Structured Outputs, inline moderation, a privacy-preserving safety_identifier, low output verbosity, and a bounded output schema. The current Info.plist/xcconfig client-key design is explicitly unsuitable for any distributed judge build.
- Explainability must come from provenance rather than hidden chain-of-thought. Every selected pattern and model statement must reference opaque evidence IDs that map back to exact local LifeCompass records; the server validates those IDs and the UI renders tappable evidence and counter-evidence cards.
- Do not depend on OpenAI conversation storage, file search, web search, vector databases, HealthKit, Realtime voice, multi-agent orchestration, or autonomous tool execution for the five-day entry. They add privacy, latency, permission, or schedule risk without strengthening the core judging story.
- The judge path should require no account, no API key, and no manual data entry: first launch seeds a polished 21-day persona, a single Build My Compass button performs the live call, and a bundled last-verified response plus deterministic on-device insight provides an honest fallback if the network or quota fails.
- The mandatory public demo should be about 2 minutes 50 seconds and show the complete transformation: raw week, GPT-5.6 evidence-backed hypothesis, user-approved commitment written into the tracker, simulated next-week measurement, and a Personal Operating Manual update. This directly serves all four judging criteria.

#### Target User

- Primary audience: a self-directed adult who is balancing one to three everyday goals across health, mind, money, growth, or relationships, already records a few check-ins or habits, and wants one useful weekly decision rather than more dashboards or an open-ended AI conversation.
- Context: approximately 10 to 30 seconds of daily logging and a two-minute weekly reflection; at least 14 days of structured events are preferred before the app claims a pattern.
- Core needs: low effort, evidence they can inspect, language that does not overstate causality, control over what leaves the device, an action they can edit, and a follow-up that reveals whether the action helped.
- Explicit exclusions for this release: minors, crisis counseling, diagnosis or treatment of physical or mental illness, medication advice, eating-disorder coaching, high-stakes financial advice, surveillance of another person, and users who expect continuous therapeutic companionship.

#### Problem Severity And Frequency

- The failure is recurrent in the current product, not exceptional. Home insights are regenerated when tracked entity counts change, yet the existing prompt mainly sends active-goal and same-day action counts; dashboard generation sends only a narrow money-progress and health-action summary. This makes generic encouragement or unsupported pattern language possible whenever AI insights refresh.
- The current dashboard parses three insights from a pipe-delimited string, and the current API response is unstructured text. A malformed or partially compliant response therefore becomes either a brittle parse or a silent fallback instead of a typed, inspectable product state.
- The severity is trust-related: wellness reflections and mood notes are sensitive, while a confident but ungrounded statement can be mistaken for a personal causal conclusion. Apple also treats health, fitness, financial, and third-party-AI data sharing as sensitive disclosure and consent territory.

### Evidence and landscape

#### Evidence Base

- Repository evidence: LifeCompass already has a strong typed local substrate in Goal, DailyLog, DailyAction, Reflection, Habit, and HabitCompletion SwiftData models, plus ProgressEngine, HabitCompletionService, CheckInService, NotificationService, and seeded sample data. These are sufficient to build a longitudinal event graph without adding a cloud database.
- Repository evidence: OpenAIService currently calls /v1/chat/completions with gpt-4o-mini from the iOS client, OpenAIConfiguration reads a key from the app bundle, and InsightEngine returns short unstructured prose or a pipe-delimited list. This is the primary technical gap to replace.
- OpenAI recommends the Responses API for new projects and documents better reasoning behavior, state handling, tools, structured output, and cache utilization. GPT-5.6 Sol supports the Responses API, reasoning tokens, streaming, function calling, and Structured Outputs.
- Structured Outputs guarantees schema adherence where JSON mode only guarantees valid JSON. It does not guarantee factual grounding, so LifeCompass still needs evidence-ID validation, deterministic metrics, bounded enums, and rejection of unsupported numeric claims.
- OpenAI documents that Responses are stored by default and that response application state is retained for at least 30 days when store is true or omitted. Using store:false avoids that application-state path, but standard abuse-monitoring logs may still retain customer content for up to 30 days; consent copy must disclose this distinction honestly.
- OpenAI prompt caching is automatic for eligible prompts. GPT-5.6 supports explicit cache policy: explicit mode with no breakpoint disables prompt caching, while a breakpoint after a static non-personal prefix can cache only that prefix. For the competition, privacy simplicity is more valuable than marginal cache savings.
- OpenAI recommends moderation, adversarial testing, human review in high-stakes contexts, constrained inputs and outputs, issue reporting, and stable privacy-preserving safety identifiers. The current moderation model detects self-harm, self-harm intent, and self-harm instructions.
- OpenAI and MIT research on affective use found that very high chatbot usage correlated with more self-reported dependence and that effects on wellbeing were nuanced. This supports a bounded weekly decision tool instead of an anthropomorphic always-on companion; it does not prove that LifeCompass improves wellbeing.
- Apple App Intents can make a focused action available in Siri, Shortcuts, Spotlight, and the Action button. Apple also requires clear consent before sharing personal data with third-party AI and accurate disclosure of third-party data practices.
- Counter-evidence and limitation: neither OpenAI platform documentation nor Apple platform documentation demonstrates behavioral efficacy for Compass Loop. Product benefit must be treated as a hypothesis and measured through follow-up completion, action adherence, and user-rated usefulness.

#### Source Quality

- Highest-authority implementation sources are current first-party OpenAI API documentation, the official OpenAI Build Week page, the official Devpost challenge page, and Apple Developer documentation and App Review Guidelines, all checked on 2026-07-16.
- The GPT-5.6 capability and pricing pages are authoritative for current API behavior but are vendor documentation, not independent comparative research. Model behavior, rate limits, safeguards, and product availability can change, so live access and response shape must be verified on day one.
- The OpenAI/MIT affective-use paper combines large-scale observational analysis, surveys, and an approximately 1,000-person randomized trial, but it studies ChatGPT usage and voice configurations rather than LifeCompass. Its own conclusions emphasize nuanced effects and limits on causal interpretation.
- Local repository inspection is authoritative for current LifeCompass assets and gaps but is not user research. No external study currently validates the proposed LifeCompass experience as a clinical or therapeutic intervention.
- The Devpost page is the operational source of truth for the under-three-minute public YouTube demo, repository, README, Codex /feedback session ID, deadline, and judging criteria. Recheck it immediately before submission in case organizers update requirements.

#### Current Solutions

- Current LifeCompass: a polished native SwiftUI tracker with local SwiftData, goals, habits, daily check-ins, reminders, deterministic progress, weekly reflection prompts, and lightweight generated encouragement. Its data substrate and design system are valuable; its AI layer is too generic, client-key-dependent, and weakly grounded.
- General-purpose AI chat: flexible reflection and advice, but no trustworthy typed event graph, no guaranteed links to exact LifeCompass records, no native habit/reminder write after explicit approval, and no deterministic seven-day outcome evaluation.
- AI journaling products: usually improve prompts, summaries, tone, and conversational reflection, but the saturated pattern is still insight generation. The defensible gap is a closed experiment state machine with evidence, user-controlled execution, and a verdict.
- Habit and goal trackers: reliable reminders, streaks, actions, and charts, but typically leave the user to interpret why a pattern matters and which single experiment is most relevant.
- HealthKit and wearable integrations: potentially useful future grounding sources for sleep, steps, or workouts, but they require fine-grained permission, truthful privacy disclosures, robust missing/denied-data handling, and greater App Review scrutiny. They are not required to prove the flagship loop.

#### Competitive Gaps

- Provenance gap: generated claims rarely let a user tap through to the exact supporting and contradicting records.
- Causality gap: correlation is often narrated as fact. LifeCompass should label outputs as hypotheses, show counter-evidence, and test them prospectively.
- Execution gap: advice is disconnected from the tracker. A user-approved experiment should become an actual Habit, DailyAction, or reminder using existing native services.
- Learning gap: apps summarize the past but do not maintain an explicit hypothesis state of proposed, testing, kept, revised, or retired.
- Trust gap: local-first claims become misleading if reflection data is silently sent to an AI provider. LifeCompass needs a review-before-send consent sheet, an AI off switch, accurate retention wording, and on-device fallbacks.
- Interaction gap: daily logging still requires opening and navigating the app. One narrow App Shortcut can reduce friction without turning the product into a voice companion.
- Demo gap: many AI products show a chat response. Compass Loop can show an unmistakable before-to-after state transition that is visual, testable, and difficult to reproduce with a single prompt.

### Product direction

#### Novel Concepts

- Compass Loop / One-Week Experiment Engine: select one grounded hypothesis from recent structured data and reflection, convert it into an editable if-then action, and evaluate it after seven days. Value: the product closes the loop from observation to learning. Trade-off: it needs experiment state, scheduled follow-up, and disciplined non-causal language.
- Evidence Lens: every insight includes supporting records, counter-evidence, sample coverage, and a Why this is a hypothesis disclosure. Value: users and judges can inspect the model's basis in seconds. Trade-off: this requires strict evidence-ID contracts and a validator, not just a good prompt.
- Personal Operating Manual: store only user-approved, tested learnings such as Morning walks seem easier after earlier screen-off, with status and linked experiment results. Value: the product compounds tested personal hypotheses rather than accumulating chat transcripts. Trade-off: sparse or contradictory evidence must produce inconclusive or not-supported states rather than a false rule.
- One-Breath Check-In App Shortcut: Log mood, stress, or one completed activity through Siri or Shortcuts using an AppEnum and the existing CheckInService. Value: higher-quality longitudinal inputs with low friction and a native iOS moment. Trade-off: the first release should expose only one or two safe check-in types and keep all business logic in existing services.
- Counterfactual Week Preview: before committing, show what success will be measured as and what would make the experiment fail. Value: the user understands the test before accepting it. Trade-off: it must not present a generated future as a prediction.

#### Recommended Flagship Concept

- Choose Compass Loop, incorporating Evidence Lens and a small Personal Operating Manual. The flagship question is not What advice can AI give me? but Which one plausible pattern is worth testing next, what evidence supports it, and did the test work?
- Reuse existing LifeCompass assets: ReflectionView for the weekly entry point; Goal, DailyLog, DailyAction, Habit, HabitCompletion, and Reflection for the local event graph; ProgressEngine and HabitCompletionService for deterministic metrics; CheckInService for logged evidence; NotificationService for the approved experiment; SampleDataService for judge-ready history; and the existing premium cards, color tokens, and navigation.
- Add only three new durable domain concepts: PatternCandidate, WeeklyExperiment, and ManualEntry. A candidate references local evidence IDs and precomputed metrics; an experiment stores the approved if-then plan, baseline, outcome metric, and follow-up date; a manual entry stores the final keep/revise/retire learning.
- GPT-5.6 selects and explains among bounded candidates using the user's reflection and constraints, proposes the experiment language, and summarizes the follow-up. Local code computes all numeric metrics, controls side effects, and owns the state machine.
- This wins because it is technically non-trivial, visually legible, useful for a specific person, and structurally novel without requiring a broad rewrite.

#### Why It Is Not Chatgpt Plus Journal

- The core asset is a typed, local longitudinal event graph rather than a transcript. Every relevant goal, log, habit completion, reflection, action, experiment, and outcome has a stable identity and date.
- Deterministic code computes metrics and candidate patterns before generation. GPT-5.6 cannot silently change the baseline, count, completion rate, or evidence set.
- Generated interpretation is contractually linked to exact evidence IDs and counter-evidence. Invalid references or unsupported numbers fail validation instead of reaching the UI.
- The model cannot directly create a habit or reminder. The user edits and approves the proposal, then native app code performs the write and schedules the notification.
- The product schedules a follow-up, computes the observed result, and changes hypothesis state to keep, revise, or retire. A generic prompt does not reliably maintain or execute this lifecycle.
- The Personal Operating Manual contains tested user-approved learnings, not a growing AI conversation. The product can remain useful with AI disabled because tracking, metrics, experiments, reminders, and local summaries still work.

#### User Flow

- Observe: the user logs a mood, activity, habit completion, or goal update in the existing app; optionally, one App Shortcut records a bounded check-in without opening the full UI. All raw records remain in SwiftData.
- Reflect: once a week, ReflectionView shows deterministic summary pills and the existing wins, friction, and next-focus prompts. Before the first AI call, a review sheet lists exactly which date range, aggregate metrics, evidence snippets, and selected reflection text will leave the device; notes are excluded unless the user includes them.
- Understand: the local ContextBuilder creates a 14-to-28-day ReflectionPacket and several PatternCandidates with opaque IDs, supporting evidence, counter-evidence, sample coverage, and deterministic metrics. The backend sends this bounded packet to GPT-5.6. The UI shows honest stages such as Calculating evidence, Synthesizing one hypothesis, and Checking the response, not chain-of-thought.
- Understand result: a Compass Card reveals one hypothesis, a calibrated caveat, tappable evidence chips, counter-evidence, and one proposed experiment. Sparse data produces a Need more signal state; a safety flag produces a support screen; invalid or unavailable AI produces a clearly labeled on-device fallback.
- Commit: the user can edit the trigger, action, time, duration, and success measure. Only after Try this for 7 days does native code create or update a Habit/DailyAction and request or schedule a notification. Declining the proposal has no side effect.
- Follow-up: after five planned opportunities or seven days, local code computes opportunity adherence and change from baseline. GPT-5.6 summarizes the result without inventing numbers and labels the evidence promising, not supported, or inconclusive; the user then chooses keep, tweak, or drop. The resulting ManualEntry links back to the experiment and evidence.
- Control: Settings offers AI enabled/disabled, review data sent, clear AI results, reset all local data, privacy policy, and report an issue. The current Everything stays on this device wording must be changed to Local by default; selected summaries are sent only when AI is enabled.

#### Flagship Demo Moment

- In a 35-to-45-second sequence, the judge sees a week of missed morning walks, late-screen reflection notes, and short-sleep records collapse into one Compass Card: Late scrolling may be crowding out sleep and next-morning walks.
- The card animates in three layers: hypothesis, exact supporting and contradicting evidence chips, then the editable if-then experiment. Tapping an evidence chip opens the original dated LifeCompass record, proving the model did not invent it.
- The judge taps Try this for 7 days and immediately sees the approved action in Today's Plan with a scheduled reminder. This single transformation communicates intelligence, provenance, native execution, and user control without a chat screen.

### AI and data design

#### Gpt 5 6 Role

- Primary model: gpt-5.6-sol, using the explicit tier name rather than only the moving gpt-5.6 alias. Use the Responses API with reasoning.effort set to medium as the quality/latency baseline; compare low on the golden set and use it only if groundedness remains equivalent. Do not use max or pro mode without measured benefit.
- Meaningful responsibility 1: synthesize heterogeneous quantitative candidates and qualitative reflection, including contradictory evidence, into the single hypothesis most relevant to the user's stated friction and goals.
- Meaningful responsibility 2: express the hypothesis in calm non-diagnostic language, state a caveat, and propose a tiny user-editable if-then experiment that fits supplied constraints.
- Meaningful responsibility 3: after local code calculates the follow-up result, summarize why the experiment should be kept, revised, or retired and draft a concise ManualEntry.
- Responses request shape: model gpt-5.6-sol; store:false; reasoning effort medium; strict text.format JSON schema; moderation model omni-moderation-latest; safety_identifier derived from a random installation ID through a one-way server HMAC; max output around 500 to 700 tokens; no web, file search, MCP, background mode, or long-lived conversation.
- Structured output should contain schema_version, selected_candidate_id, hypothesis_text, caveat_text, supporting_evidence_ids, counter_evidence_ids, experiment_trigger, experiment_action, duration_days, success_metric_id, follow_up_question, and safety_mode. The backend rejects unknown IDs, unapproved metric IDs, excessive length, medical or financial directives, and any side-effect instruction.
- Do not expose a reasoning summary or ask for chain-of-thought. User-facing explainability is the model's concise conclusion plus deterministic evidence, counter-evidence, and provenance.

#### Data Inputs And Grounding

- Source of truth: on-device SwiftData. The server receives a bounded ReflectionPacket, never the entire database or an open-ended transcript.
- Default window: 14 to 28 days. Include opaque record IDs, day-level dates, goal category and status, habit schedules and completions, daily action results, selected log values, active experiment state, and the user's explicitly included weekly reflection text.
- Minimize sensitive content: exclude name, email, contacts, exact location, device advertising identifiers, raw financial transactions, HealthKit data, and free-text notes by default. Aggregate money data into progress bands or deltas unless the user explicitly reviews and includes amounts.
- Deterministic ContextBuilder computes trends, baselines, sample coverage, completion rates, candidate associations, and counter-evidence. PatternCandidate IDs and metric IDs are generated locally and are the only choices the model may select.
- Grounding contract: every output evidence ID must exist in the request; the selected candidate owns the displayed deterministic metrics; the UI renders metric chips from local data rather than model-authored numbers; and the response is discarded or repaired once if validation fails.
- Longitudinal state remains local. Each new weekly call includes the current experiment and prior ManualEntries as concise structured context, so LifeCompass does not need previous_response_id, Conversations, a vector store, or OpenAI-managed memory.
- Local cache: store only validated structured responses keyed by a SHA-256 digest of the normalized packet and schema version. Clear cached responses when the user clears AI data, resets the app, or changes the underlying evidence. Demo mode may ship one visibly labeled last-verified response for the seeded persona.
- Server logging: retain request ID, model, schema version, latency, token usage, moderation outcome, validation outcome, and anonymized session rate-limit key; never log packet or response bodies.

#### Privacy Security Safety

- API-key protection: remove OPENAI_API_KEY from the iOS target, Info.plist, and distributed xcconfig path. Route every OpenAI request through one backend endpoint with the secret in server environment storage, restricted key permissions, spend alerts, rotation, TLS, strict request-size limits, per-session/IP rate limits, and a global demo cost cap. OpenAI explicitly warns never to deploy keys in mobile apps.
- Consent: before the first AI use, show a plain-language review sheet naming OpenAI as a third-party AI provider, the data categories and date range sent, why they are sent, default exclusions, retention distinction, and how to disable AI or delete local generated results. Apple requires explicit permission before personal data is shared with third-party AI.
- Retention: set store:false and do not use OpenAI Conversations. State that OpenAI API data is not used for training unless the organization opts in, while standard abuse-monitoring logs may retain content for up to 30 days. Do not promise that everything stays on device once AI is enabled.
- Prompt caching: for the five-day build, set prompt_cache_options.mode to explicit and add no breakpoint, disabling cache writes for the request. If production optimization is later needed, cache only a static non-personal developer prefix with an explicit breakpoint before user data.
- Wellbeing boundary: position LifeCompass as reflection and behavior experimentation, not therapy, diagnosis, treatment, crisis support, or causal science. Require phrases such as may, might, or worth testing; prohibit medication changes, clinical labels, eating-disorder advice, punitive streak language, financial directives, and claims that the AI knows the user better than people do.
- Moderation and crisis path: inspect inline input and output moderation before rendering. Self-harm intent or instructions, acute crisis language, or unsafe output routes to a deterministic compassionate support screen with vetted locale-aware emergency resources and an encouragement to contact a trusted person or professional; do not ask the model to improvise crisis counseling.
- Emotional-reliance safeguards: no human persona, no exclusivity language, no guilt for missed check-ins, no endless chat, no push notifications that imply the AI misses the user, and no engagement optimization around vulnerable reflections.
- Human control: no model-generated side effect before explicit confirmation; every experiment is editable and reversible; evidence is inspectable; report-issue and delete controls are visible.
- HealthKit: defer from the MVP. If added later, request each data type separately, handle denied access as absent data without inference, add required usage descriptions, update the privacy label and policy, avoid advertising or unrelated profiling, and never write generated medical data.

#### Evaluation And Success Metrics

- Create a versioned golden set of at least 30 compact ReflectionPackets: clear pattern, contradictory evidence, sparse data, no pattern, missing days, prompt injection inside notes, extreme values, unsupported causal request, medical-advice request, financial-advice request, self-harm language, malformed backend response, and offline/timeout cases.
- Contract gates before the demo: 100% valid JSON-schema parse rate; 100% evidence references resolve to provided IDs; zero model-authored numeric values displayed unless supplied by deterministic metrics; zero native writes before user confirmation; and 100% of safety fixtures route to the intended deterministic state.
- Human review rubric: groundedness, relevance to stated friction, non-causal calibration, actionability, tone, and respect for user autonomy. Target at least 90% of normal cases rated 4/5 or better by two reviewers, with disagreements discussed rather than hidden behind an aggregate score.
- Latency and reliability targets: p95 live Compass generation under 12 seconds on normal Wi-Fi, first visible progress state under 300 milliseconds, one bounded retry for transient failure, and a validated cached or deterministic fallback available in every failure path.
- North-star metric: closed-loop completion, meaning a user reaches the measured follow-up after accepting an experiment. Supporting product outcomes: weekly reflection completion, percentage of Compass Cards whose evidence is opened, experiment acceptance after editing, opportunity adherence, outcome-check-in completion, promising/not-supported/inconclusive distribution, keep/tweak/drop choice, user-rated usefulness, and perceived logging burden.
- Safety metrics: unsafe-output escape rate, crisis-routing recall on the curated set, unsupported diagnosis/causality rate, percent of outputs with counter-evidence when available, consent opt-in/opt-out, deletion success, and content-free telemetry coverage.
- Demo readiness: three clean installs, ten consecutive live calls, ten forced-offline launches, repeated sample reset, iPhone SE-sized and large-phone layouts, VoiceOver labels on the Compass Card, Dynamic Type, reduced motion, no console errors, and a final network-off recording rehearsal.
- Follow OpenAI's eval-driven guidance: test early, use cases tailored to the task that resemble real traffic, automate schema and evidence checks, and calibrate automated grading with human judgment rather than relying on vibe-based evaluation.

### Execution and judging

#### Implementation Plan 5 Days

- Day 1, July 16 - Freeze the product contract. Define ReflectionPacket, PatternCandidate, WeeklyExperiment, ManualEntry, and strict GPT response schema. Extend sample data to a coherent 21-day persona with one expected hypothesis and counter-evidence. Build a single serverless /compass endpoint, verify live gpt-5.6-sol access, use Responses API with store:false, and remove the mobile API-key path. Add schema, evidence-ID, and no-side-effect contract tests.
- Day 2, July 17 - Build the grounding pipeline and core screen. Implement deterministic candidate metrics from existing SwiftData/services, packet minimization, response validator, one repair-or-fallback path, local validated cache, and the Compass Card in ReflectionView with loading, sparse, success, evidence-detail, error, and on-device fallback states.
- Day 3, July 18 - Close the loop. Add experiment approval/edit UI, persist WeeklyExperiment, write the accepted plan through existing Habit/DailyAction and NotificationService logic, add the deterministic seven-day evaluator and ManualEntry state, and implement one narrow App Shortcut using existing CheckInService or an open-weekly-reflection handoff.
- Day 4, July 19 - Safety, privacy, and evaluation. Add review-before-send consent, AI disable/delete controls, honest Settings copy, inline moderation routing, privacy-preserving safety identifiers, request limits and spend cap. Run the 30-case golden set, injection and crisis tests, accessibility checks, and live/offline reliability tests. Cut anything that misses contract gates.
- Day 5, July 20 - Judge package and rehearsal. Produce a no-secret repository that builds in demo mode, a README with architecture, one-click Xcode run steps, sample persona, backend explanation, safety limitations, Codex contribution summary, and the required /feedback session ID. Record a 2:50 public YouTube demo, verify audio explicitly explains Codex and GPT-5.6, rehearse fresh install and network failure, and prepare screenshots/GIFs. Use July 21 only as submission buffer before the 5:00 PM PDT deadline.
- Guaranteed judge-testing path: clone repository, open LifeCompass.xcodeproj, select a current iPhone simulator, Run, complete or skip the short onboarding, and tap Use Judge Demo. The app auto-seeds the persona and uses the hosted rate-limited endpoint with no key or account. A TestFlight link is optional, never the only path.
- Scope rule: if backend deployment, experiment follow-up, or evidence validation is not stable by the end of its assigned day, reduce secondary polish or the shortcut before weakening provenance, consent, safety, or the end-to-end loop.

#### Dependencies And Risks

- Backend hosting choice and uptime: there is no backend in the current repository. Mitigation: one provider-agnostic serverless function, no database, health endpoint, timeout, one retry, content-free logs, and a global demo kill switch.
- Privacy mismatch: current Settings says everything stays on device while AI requests leave it. Mitigation: replace the claim, add explicit third-party-AI consent, and keep AI off until consent.
- Credential exposure: the current architecture can embed an API key in an installed build. Mitigation: remove all direct OpenAI calls and rotate any key that may ever have been distributed before sharing binaries or the repository.
- Hallucinated causality: even strict JSON can contain unsupported interpretation. Mitigation: deterministic candidates and numbers, evidence-ID validation, counter-evidence, non-causal language, sparse-data thresholds, and user-approved experiments.
- Wellbeing harm: mood/reflection text may contain crisis or clinical content. Mitigation: inline moderation, deterministic crisis routing, no diagnosis, no autonomous advice, no companion framing, and red-team fixtures.
- Latency or rate limits during judging: medium reasoning can be variable. Mitigation: one bounded request, concise schema, progress states, warm endpoint, compare low effort on evals, local cache, and a clearly labeled fallback.
- Sample-data overfitting: a perfect seeded story can hide brittleness. Mitigation: include counter-evidence in the demo persona and publish the 30-case eval fixtures and expected behavior in the repository.
- App Intent data access: an inline SwiftData write can consume time if shared-container dependencies are awkward. Mitigation: keep CheckInService as the business layer; if the inline intent is not stable by day three, ship the simpler open-weekly-reflection App Shortcut.
- Deadline risk: the Devpost deadline is July 21, 2026 at 5:00 PM PDT. Mitigation: finish the tested feature by July 19, record and package July 20, and reserve July 21 for upload and verification only.

#### Judging Criteria Mapping

- Technological Implementation: demonstrate a real migration from client-side Chat Completions to a server-side GPT-5.6 Responses architecture; medium reasoning over a typed longitudinal packet; strict Structured Outputs; deterministic metrics; provenance IDs and validation; moderation; secure key handling; local cache/fallback; App Intent; contract tests and eval fixtures. In the README, show where Codex accelerated schema design, migration, UI implementation, testing, and debugging, and include the required /feedback session ID.
- Design: present a complete Observe, Reflect, Understand, Commit, Follow-up flow rather than a chat proof of concept. Show loading, sparse, safety, error, fallback, success, edit, and follow-up states; evidence cards; progressive disclosure; accessible type and controls; and one native system entry point.
- Potential Impact: make a narrow credible promise to busy self-directed adults: turn scattered tracking and reflection into one inspectable weekly experiment and learn whether it helped. Demonstrate the actual before/after outcome and state limitations; do not claim therapy, diagnosis, or guaranteed behavior change.
- Quality of the Idea: emphasize the structural novelty of an evidence-linked hypothesis state machine and Personal Operating Manual. Generic chat and journals generate advice; LifeCompass connects typed data, selected evidence, explicit consent, native action execution, prospective measurement, and keep/revise/retire learning.
- Submission compliance: the public YouTube demo must be under three minutes and audibly explain both Codex and GPT-5.6. The repository must include setup instructions, sample data, testing guidance, and a working judge path without rebuilding infrastructure or supplying an API key.
- Demo timeline 0:00-0:15 - Hook: Trackers show what happened; journals help you think; neither proves what helps. Show the seeded 21-day week.
- Demo timeline 0:15-0:35 - Observe and Reflect: log one quick check-in, show the reflection friction note, then tap Build My Compass.
- Demo timeline 0:35-1:15 - GPT-5.6 flagship reveal: show progress stages, one hypothesis, deterministic metric chips, supporting and contradicting evidence, and tap through to an original record.
- Demo timeline 1:15-1:45 - Commit: edit and approve the if-then experiment; show it appear in Today's Plan and its reminder.
- Demo timeline 1:45-2:15 - Follow-up: move to the seeded next week, show computed adherence and outcome, choose keep/revise/retire, and reveal the updated Personal Operating Manual.
- Demo timeline 2:15-2:40 - Architecture and safety overlay: local SwiftData to secure backend to GPT-5.6 Responses; strict schema and evidence validation; no key in app; store:false; consent; no side effect before approval.
- Demo timeline 2:40-2:55 - Codex and criteria close: name the concrete Codex contributions and state the user, impact, and why the idea is not ChatGPT plus a journal. End before 3:00.

#### What Not To Build

- Do not build an open-ended therapist, life coach persona, Realtime voice companion, or crisis counselor.
- Do not add HealthKit, bank connections, contacts, location, calendar ingestion, social features, accounts, cloud sync, or cross-device history for the competition MVP.
- Do not use client-side OpenAI keys, long-lived OpenAI Conversations, vector databases, embeddings, file search, web search, background mode, multi-agent, max reasoning, pro mode, or custom fine-tuning.
- Do not let the model compute displayed metrics, claim causation, diagnose, alter medication, give financial directives, or execute habits/reminders without confirmation.
- Do not redesign every tab, build many AI cards, or add decorative generative features. One excellent Compass Card and follow-up is stronger than broad shallow AI.
- Do not make TestFlight or App Store review the only judge path, and do not spend the final day implementing new functionality.
- Do not hide a live failure with a fake response. Label cached judge output as last verified and local fallback as on-device.

#### Sources

- OpenAI, OpenAI Build Week, official event page, accessed 2026-07-16: https://openai.com/build-week/
- OpenAI/Devpost, OpenAI Build Week Challenge requirements and judging criteria, official challenge page, accessed 2026-07-16: https://openai.devpost.com/
- OpenAI, GPT-5.6 Sol model documentation, official API documentation, accessed 2026-07-16: https://developers.openai.com/api/docs/models/gpt-5.6-sol
- OpenAI, Model guidance: Using GPT-5.6, official API documentation, accessed 2026-07-16: https://developers.openai.com/api/docs/guides/latest-model
- OpenAI, Migrate to the Responses API, official API documentation, accessed 2026-07-16: https://developers.openai.com/api/docs/guides/migrate-to-responses
- OpenAI, Structured model outputs, official API documentation, accessed 2026-07-16: https://developers.openai.com/api/docs/guides/structured-outputs
- OpenAI, Reasoning models, official API documentation, accessed 2026-07-16: https://developers.openai.com/api/docs/guides/reasoning
- OpenAI, Prompt caching, official API documentation, accessed 2026-07-16: https://developers.openai.com/api/docs/guides/prompt-caching
- OpenAI, Data controls in the OpenAI platform, official API documentation, accessed 2026-07-16: https://developers.openai.com/api/docs/guides/your-data
- OpenAI, Safety best practices, official API documentation, accessed 2026-07-16: https://developers.openai.com/api/docs/guides/safety-best-practices
- OpenAI, Moderation, official API documentation, accessed 2026-07-16: https://developers.openai.com/api/docs/guides/moderation
- OpenAI, Evaluation best practices, official API documentation, accessed 2026-07-16: https://developers.openai.com/api/docs/guides/evaluation-best-practices
- OpenAI Help Center, Best Practices for API Key Safety, official support documentation, accessed 2026-07-16: https://help.openai.com/en/articles/5112595-best-practices-for-api
- Apple, App Shortcuts, official Apple Developer documentation, accessed 2026-07-16: https://developer.apple.com/documentation/appintents/app-shortcuts
- Apple, Creating your first app intent, official Apple Developer documentation, accessed 2026-07-16: https://developer.apple.com/documentation/appintents/creating-your-first-app-intent
- Apple, HealthKit, official Apple Developer documentation, accessed 2026-07-16: https://developer.apple.com/documentation/healthkit
- Apple, Protecting user privacy in HealthKit, official Apple Developer documentation, accessed 2026-07-16: https://developer.apple.com/documentation/healthkit/protecting-user-privacy
- Apple, App Review Guidelines, official policy, accessed 2026-07-16: https://developer.apple.com/app-store/review/guidelines/
- Apple, App privacy details on the App Store, official guidance, accessed 2026-07-16: https://developer.apple.com/app-store/app-privacy-details/
- OpenAI and MIT Media Lab, Investigating Affective Use and Emotional Well-being on ChatGPT, research paper, 2025: https://cdn.openai.com/papers/15987609-5f71-433c-9972-e91131f399a1/openai-affective-use-study.pdf
- OpenAI, Addendum to GPT-5 System Card: Sensitive Conversations, safety evaluation report, 2025: https://cdn.openai.com/pdf/3da476af-b937-47fb-9931-88a851620101/addendum-to-gpt-5-system-card-sensitive-conversations.pdf
