# Compass Loop Implementation Plan
> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Turn LifeCompass into a competition-ready, closed-loop reflection app that generates one evidence-linked GPT-5.6 hypothesis, creates one user-approved seven-day experiment, measures the result locally, and records the user’s decision in a Personal Operating Manual.

**Architecture:** Keep SwiftData as the durable local source of truth. Calculate eligible patterns, evidence IDs, metrics, and follow-up verdicts deterministically on-device. Send only a bounded, consented, request-scoped packet to one server endpoint. The server calls GPT-5.6 Sol with the Responses API and strict Structured Outputs, then both server and client validate every returned identifier. GPT-5.6 may explain and phrase a proposal; it never calculates authoritative metrics, writes local data, schedules notifications, or makes clinical/causal claims.

**Tech Stack:** Swift 5.9, SwiftUI, Observation, SwiftData, UserNotifications, XCTest, Node.js 24, TypeScript, Vercel Functions, Vitest, OpenAI Responses API, GPT-5.6 Sol.

## Global Constraints

- Preserve the baseline commit `f662a06` as the pre–Build Week snapshot.
- Work on branch `feat/compass-loop` in `.worktrees/compass-loop`.
- Use test-first order: add the focused test, run the red command, implement the smallest behavior, run green, then commit.
- Run `xcodegen generate` after every Swift file addition, move, or deletion and before each Xcode compile/test gate so the generated project includes the test under development.
- Until an iPhone Simulator is booted, use `xcodebuild build-for-testing` as the red/green compile gate and record iOS runtime tests as pending. Once the user boots a Simulator, run the full XCTest suite before completion.
- Never open, print, log, copy, or commit `Config/OpenAISecrets.xcconfig`.
- The existing OpenAI credential must be rotated externally before distribution.
- No OpenAI key, direct OpenAI URL, or bearer token may remain in the iOS target.
- No model request occurs before explicit consent.
- Reflection text is excluded by default and capped at 500 characters per field when included.
- Use one pattern in the deadline MVP: outdoor-time exposure associated with same-day stress.
- Use one active Compass experiment at a time.
- Use half-open date windows and fixed Gregorian UTC calendars in tests.
- Numeric facts and verdicts are deterministic; AI prose is non-authoritative.
- Every AI evidence, candidate, and metric identifier must be a subset of the request packet.
- Always show at least one counter-signal when an eligible candidate exists.
- Use “may,” “associated,” “promising,” “not supported,” and “inconclusive”; never claim cause, diagnosis, treatment, or guaranteed improvement.
- Preserve normal reflection, tracking, and follow-up when the AI backend is unavailable.
- Demo fallback must be visibly labeled and exact-packet validated.
- Do not deploy, publish, or submit without a separate explicit authorization.

---

## Task 1: Establish the secure local/backend boundary

**Files:**

- Create: `LifeCompass/Services/AIBackendConfiguration.swift`
- Create: `LifeCompass/Services/LocalInsightEngine.swift`
- Create: `LifeCompassTests/AIBackendConfigurationTests.swift`
- Create: `LifeCompassTests/LocalInsightEngineTests.swift`
- Modify: `LifeCompass/Features/Home/HomeView.swift`
- Modify: `LifeCompass/Features/Dashboard/DashboardView.swift`
- Modify: `LifeCompass/Features/GoalDetail/GoalDetailView.swift`
- Modify: `LifeCompass/Features/Settings/SettingsView.swift`
- Modify: `LifeCompass/Resources/Info.plist`
- Modify: `project.yml`
- Delete: `LifeCompass/Services/OpenAIConfiguration.swift`
- Delete: `LifeCompass/Services/OpenAIService.swift`
- Delete: `LifeCompass/Services/InsightEngine.swift`
- Delete: `Config/OpenAISecrets.xcconfig.example`
- Modify: `LifeCompassTests/ProgressEngineTests.swift`

- [ ] Add `AIBackendConfigurationTests` covering:

  ```swift
  func testEndpointRequiresHTTPS()
  func testEndpointRejectsEmptyPlaceholderAndDirectOpenAIHost()
  func testEndpointAppendsCompassPathWithoutLosingBasePath()
  ```

- [ ] Add `LocalInsightEngineTests` covering deterministic home, dashboard, and suggested-action output without any client configuration.
- [ ] Run the red compile gate:

  ```bash
  xcodegen generate
  xcodebuild -project LifeCompass.xcodeproj -scheme LifeCompass \
    -destination 'generic/platform=iOS Simulator' build-for-testing
  ```

  Expected: failure because `AIBackendConfiguration` and `LocalInsightEngine` do not exist.

- [ ] Implement:

  ```swift
  enum AIBackendConfiguration {
      static func endpoint(from infoDictionary: [String: Any]) -> URL?
      static func compassEndpoint(baseURL: URL) -> URL
  }

  enum LocalInsightEngine {
      static func homeInsight(goals: [Goal], logs: [DailyLog], actions: [DailyAction]) -> String
      static func dashboardInsights(goals: [Goal], logs: [DailyLog], actions: [DailyAction]) -> [String]
      static func suggestedAction(for goal: Goal) -> String
  }
  ```

- [ ] Update call sites to use local deterministic insights. Remove passive network refreshes while preserving their current async task structure if that minimizes view churn.
- [ ] Replace Settings’ “everything stays on this device” claim with the accurate consent-based copy from `BUILD_WEEK.md`.
- [ ] Remove `OpenAIAPIKey`, `OPENAI_API_KEY`, the secret xcconfig bindings, and the configuration sanitizer test.
- [ ] Add public `AIBackendBaseURL: "$(AI_BACKEND_BASE_URL)"` to Info.plist/project settings with an empty build default; no secret or private URL is committed.
- [ ] Regenerate the Xcode project with:

  ```bash
  xcodegen generate
  ```

- [ ] Run green compile and security gates:

  ```bash
  xcodebuild -project LifeCompass.xcodeproj -scheme LifeCompass \
    -destination 'generic/platform=iOS Simulator' build-for-testing
  rg -n 'OpenAIAPIKey|OPENAI_API_KEY|api\\.openai\\.com|Authorization: Bearer|sk-[A-Za-z0-9_-]{16,}' \
    LifeCompass LifeCompassTests project.yml LifeCompass.xcodeproj Config
  ```

  Expected: build succeeds; scan returns no matches.

- [ ] Commit:

  ```bash
  git add LifeCompass LifeCompassTests project.yml LifeCompass.xcodeproj Config
  git commit -m "security: move AI access behind backend boundary"
  ```

## Task 2: Build the deterministic evidence and follow-up engine

**Files:**

- Create: `LifeCompass/Models/CompassEnums.swift`
- Create: `LifeCompass/Services/CompassLoopEngine.swift`
- Create: `LifeCompassTests/CompassLoopEngineTests.swift`

- [ ] Add these domain types:

  ```swift
  enum PatternKind: String, Codable { case outdoorTimeAndStress }
  enum OutcomeDirection: String, Codable { case lowerIsBetter, higherIsBetter }
  enum CompassConfidence: String, Codable { case low, medium, high }
  enum ExperimentVerdict: String, Codable { case promising, notSupported, inconclusive }
  enum ExperimentVerdictReason: String, Codable {
      case experimentInProgress
      case cancelled
      case invalidConfiguration
      case insufficientAdherence
      case insufficientBaselineOutcomes
      case insufficientExperimentOutcomes
      case meaningfulImprovement
      case belowMeaningfulChange
      case oppositeDirection
  }
  enum ExperimentDecision: String, Codable { case keep, tweak, collectMore, stop }
  enum CompassSource: String, Codable { case live, demoFallback, localFallback }
  ```

- [ ] Add focused tests:

  ```swift
  func testCandidateUsesLatestValidStressLogPerDayAndHalfOpenWindow()
  func testCandidateGroupsStressByOutdoorTimeAndCapturesUsedEvidenceIDs()
  func testCandidateIncludesCounterEvidenceFromComparisonDays()
  func testEvidenceRequiresEightTotalDaysAndThreePerGroup()
  func testEvidenceRequiresHalfPointImprovementInExpectedDirection()
  func testFollowUpIsInconclusiveBeforeExperimentEnd()
  func testFollowUpIsInconclusiveBelowThreeOfFiveCompletions()
  func testFollowUpIsInconclusiveWithInsufficientPeriodOutcomes()
  func testFollowUpIsPromisingForHalfPointLowerStress()
  func testFollowUpIsNotSupportedForSmallerOrOppositeChange()
  func testFollowUpIgnoresWrongHabitWrongLogTypeAndDuplicateDays()
  ```

- [ ] Run the focused red compile gate:

  ```bash
  xcodegen generate
  xcodebuild -project LifeCompass.xcodeproj -scheme LifeCompass \
    -destination 'generic/platform=iOS Simulator' build-for-testing
  ```

  Expected: failure on missing Compass types.

- [ ] Implement:

  ```swift
  struct MetricSummary: Equatable {
      let sampleCount: Int
      let mean: Double?
  }

  struct PatternCandidate: Identifiable, Equatable {
      var id: String { patternKind.rawValue }
      let patternKind: PatternKind
      let exposureLogType: LogType
      let outcomeLogType: LogType
      let outcomeDirection: OutcomeDirection
      let window: DateInterval
      let exposedOutcome: MetricSummary
      let comparisonOutcome: MetricSummary
      let supportingEvidenceLogIDs: [UUID]
      let counterEvidenceLogIDs: [UUID]
      var improvementDelta: Double?
  }

  struct PatternEvidencePolicy: Equatable {
      static let weekly = Self(
          minimumTotalOutcomeDays: 8,
          minimumOutcomeDaysPerGroup: 3,
          minimumImprovement: 0.5
      )
  }

  struct FollowUpPolicy: Equatable {
      static let weekly = Self(
          minimumOutcomeDaysPerPeriod: 3,
          minimumCompletedOpportunities: 3,
          minimumAdherenceRate: 0.60
      )
  }

  struct ExperimentEvaluationInput: Equatable {
      let actionHabitId: UUID
      let outcomeLogType: LogType
      let outcomeDirection: OutcomeDirection
      let baselineWindow: DateInterval
      let experimentWindow: DateInterval
      let plannedOpportunityCount: Int
      let minimumMeaningfulChange: Double
      let wasCancelled: Bool
  }

  enum CompassLoopEngine {
      static func outdoorTimeStressCandidate(
          from logs: [DailyLog],
          window: DateInterval,
          calendar: Calendar = .current
      ) -> PatternCandidate

      static func validateEvidence(
          for candidate: PatternCandidate,
          policy: PatternEvidencePolicy = .weekly
      ) -> PatternEvidenceValidation

      static func followUp(
          for experiment: ExperimentEvaluationInput,
          logs: [DailyLog],
          completions: [HabitCompletion],
          asOf date: Date = .now,
          calendar: Calendar = .current,
          policy: FollowUpPolicy = .weekly
      ) -> ExperimentFollowUp
  }
  ```

- [ ] Enforce:

  - latest valid finite stress score in `1...10` per local calendar day;
  - any positive `.outdoorTime` value means exposure;
  - half-open windows;
  - positive improvement always means better;
  - transparent heuristic thresholds, not statistical-significance claims;
  - no verdict before the experiment end;
  - adherence and outcome minimums before a supported verdict.

- [ ] Run green compile and, once a Simulator is booted, the focused XCTest class:

  ```bash
  xcodebuild test -project LifeCompass.xcodeproj -scheme LifeCompass \
    -destination 'platform=iOS Simulator,id=<BOOTED_SIMULATOR_UDID>' \
    -only-testing:LifeCompassTests/CompassLoopEngineTests
  ```

- [ ] Commit:

  ```bash
  git add LifeCompass/Models/CompassEnums.swift \
    LifeCompass/Services/CompassLoopEngine.swift \
    LifeCompassTests/CompassLoopEngineTests.swift
  git commit -m "feat: add deterministic Compass evidence engine"
  ```

## Task 3: Add durable draft, experiment, and learning state

**Files:**

- Create: `LifeCompass/Models/GeneratedCompass.swift`
- Create: `LifeCompass/Models/CompassExperiment.swift`
- Create: `LifeCompass/Models/CompassLearning.swift`
- Create: `LifeCompass/Services/CompassExperimentCoordinator.swift`
- Create: `LifeCompassTests/CompassPersistenceTests.swift`
- Modify: `LifeCompass/App/LifeCompassApp.swift`
- Modify: `LifeCompass/Services/SampleDataService.swift`
- Modify: `LifeCompass/Services/NotificationService.swift`

- [ ] Add persistence tests:

  ```swift
  func testGeneratedCompassSurvivesContextRecreation()
  func testApprovalCreatesExactlyOneHabitAndExperimentAndDeletesDraft()
  func testApprovalRollbackLeavesDraftWhenSaveFails()
  func testCancellationArchivesExperimentHabitAndCancelsReview()
  func testFollowUpDecisionCreatesOneLearning()
  func testResetAllDataDeletesCompassModels()
  ```

- [ ] Run `xcodegen generate`, then the red compile gate; expect missing model and coordinator symbols.
- [ ] Implement `GeneratedCompass` with:

  - unique `id`;
  - request ID;
  - pattern kind;
  - hypothesis, confidence, caveat, and alternative explanation;
  - supporting and counter-evidence local UUID strings;
  - experiment title, cue, action, fallback;
  - duration, opportunities, outcome log type;
  - source, reflection-included flag, generated date.

- [ ] Implement `CompassExperiment` with:

  - unique `id`;
  - pattern kind;
  - linked habit UUID;
  - title, cue, action, fallback;
  - outcome type/direction;
  - baseline and experiment half-open date windows;
  - planned opportunities and meaningful-change threshold;
  - verdict, reason, decision, reviewed/cancelled/created dates.

- [ ] Add `CompassExperiment.evaluationInput` so the persistent model adapts to the pure engine input without making Task 2 depend on SwiftData.

- [ ] Implement `CompassLearning` with:

  - unique `id`;
  - experiment UUID;
  - pattern kind;
  - verdict and user decision;
  - deterministic title and summary;
  - baseline/experiment means and adherence;
  - creation date.

- [ ] Implement `CompassExperimentCoordinator`:

  ```swift
  @MainActor
  enum CompassExperimentCoordinator {
      static func approve(
          draft: GeneratedCompass,
          editedPlan: ApprovedCompassPlan,
          in context: ModelContext,
          calendar: Calendar = .current
      ) async throws -> CompassExperiment

      static func cancel(
          experiment: CompassExperiment,
          in context: ModelContext
      ) async throws

      static func recordDecision(
          _ decision: ExperimentDecision,
          followUp: ExperimentFollowUp,
          for experiment: CompassExperiment,
          in context: ModelContext
      ) throws -> CompassLearning
  }
  ```

- [ ] Approval inserts a real Habit and one experiment, deletes the draft, performs one atomic save, then schedules notifications. Notification permission is requested only after the user taps Approve & Schedule.
- [ ] Treat an experiment as active while both `cancelledAt` and `reviewedAt` are nil. Keep/Collect More may leave the approved Habit active; Tweak/Stop archive it. Collect More closes the current experiment and any continuation is a later new experiment.
- [ ] Add one-shot follow-up notification scheduling/cancellation with a `compass.followup.` identifier prefix.
- [ ] Register all three models in the app schema and delete them in reset.
- [ ] Run green compile and focused runtime tests when a Simulator is available.
- [ ] Commit:

  ```bash
  git add LifeCompass/App LifeCompass/Models LifeCompass/Services \
    LifeCompassTests/CompassPersistenceTests.swift
  git commit -m "feat: persist Compass experiments and learnings"
  ```

## Task 4: Define minimized contracts, validation, client, and coordinator

**Files:**

- Create: `LifeCompass/Services/CompassContracts.swift`
- Create: `LifeCompass/Services/CompassContextBuilder.swift`
- Create: `LifeCompass/Services/CompassResponseValidator.swift`
- Create: `LifeCompass/Services/CompassAPIClient.swift`
- Create: `LifeCompass/Services/CompassCoordinator.swift`
- Create: `LifeCompassTests/CompassContextBuilderTests.swift`
- Create: `LifeCompassTests/CompassResponseValidatorTests.swift`
- Create: `LifeCompassTests/CompassAPIClientTests.swift`
- Create: `LifeCompassTests/CompassCoordinatorTests.swift`

- [ ] Add Codable request/response fixtures matching:

  ```swift
  struct CompassRequest: Codable, Equatable {
      let schemaVersion: String
      let requestId: UUID
      let mode: CompassRequestMode
      let window: CompassWindow
      let consent: CompassConsent
      let metrics: [CompassMetric]
      let evidence: [CompassEvidence]
      let candidates: [CompassCandidate]
      let reflection: CompassReflectionContext?
  }

  enum CompassResponse: Codable, Equatable {
      case compass(CompassResponseEnvelope)
      case insufficientData(requestId: UUID, messageCode: String)
      case safetyRedirect(requestId: UUID, messageCode: String)
  }

  protocol CompassGenerating: Sendable {
      func generate(request: CompassRequest) async throws -> CompassResponse
  }
  ```

- [ ] Request limits:

  - encoded body at most 64 KB;
  - at most 12 metrics, 24 evidence items, and 5 candidates;
  - reflection fields at most 500 characters;
  - no raw UUID, notes, identity statements, arbitrary prompt, model, tool, or schema field;
  - request-scoped IDs such as `m1`, `e1`, and `c1`.

- [ ] Add tests:

  ```swift
  func testBuilderDoesNotRequestAIWhenEvidenceIsSparse()
  func testBuilderUsesRequestScopedAliasesAndExcludesRawUUIDsAndNotes()
  func testBuilderExcludesReflectionByDefaultAndTruncatesWhenConsented()
  func testValidatorRejectsUnknownCandidateEvidenceAndMetricIDs()
  func testValidatorRejectsMultipleCommitmentsInvalidDurationAndUnsafeLengths()
  func testClientSendsPOSTJSONAndDecodesCompass()
  func testClientMaps429TimeoutMalformedAndServerErrorsToStableCases()
  func testCoordinatorDoesNotCallClientBeforeConsent()
  func testCoordinatorPersistsValidatedDraft()
  func testCoordinatorUsesClearlyLabeledLocalFallbackAfterFailure()
  ```

- [ ] Run `xcodegen generate`, then the red compile gate; expect missing contract/client/coordinator symbols.
- [ ] Implement `CompassContextBuilder` using the eligible local candidate and an alias-to-local-UUID map that never leaves the device.
- [ ] Implement `CompassResponseValidator` to reject unknown IDs, duplicate commitments, invalid durations/opportunities, empty evidence, and unbounded strings.
- [ ] Implement closure-injected `CompassAPIClient` with `URLSession`, ISO-8601 JSON, no provider-specific errors, no body logging, and an HTTPS-only endpoint.
- [ ] Implement `CompassCoordinator` as the only generation orchestrator:

  ```swift
  @MainActor
  @Observable
  final class CompassCoordinator {
      private(set) var state: CompassGenerationState
      func prepare(snapshot: CompassSnapshot, includeReflection: Bool) -> CompassPreparation
      func generate(preparation: CompassPreparation) async
      func retry() async
      func useLocalFallback()
      func dismissDraft(in context: ModelContext) throws
  }
  ```

- [ ] Persist only validated or explicitly labeled fallback drafts. Cancellation is not shown as an error.
- [ ] Run green compile and focused runtime tests when a Simulator is available.
- [ ] Commit:

  ```bash
  git add LifeCompass/Services/Compass* LifeCompassTests/Compass*
  git commit -m "feat: add validated Compass generation pipeline"
  ```

## Task 5: Build the GPT-5.6 backend with strict structured output

**Files:**

- Create: `backend/api/v1/compass.ts`
- Create: `backend/src/contracts/compass.ts`
- Create: `backend/src/openai/generateCompass.ts`
- Create: `backend/src/security/requestGuards.ts`
- Create: `backend/tests/compass.test.ts`
- Create: `backend/tests/generateCompass.test.ts`
- Create: `backend/package.json`
- Create: `backend/tsconfig.json`
- Create: `backend/vercel.json`
- Create: `backend/.env.example`

- [ ] Initialize a standalone Node 24 TypeScript package under `backend`; do not put server dependencies in the Xcode project.
- [ ] Add Vitest tests first:

  ```text
  accepts a valid minimized request
  rejects non-POST and non-JSON requests
  rejects extra fields and unsupported schema versions
  rejects oversized bodies arrays and reflection fields
  rejects client prompt model tools and output schema fields
  maps moderation flag to safety_redirect
  maps refusal timeout 429 malformed output and provider 5xx to stable codes
  rejects response IDs absent from the request
  never logs reflection text provider payloads install IDs or secrets
  passes user text as data without changing fixed instructions model or schema
  ```

- [ ] Run:

  ```bash
  cd backend
  npm test
  ```

  Expected: red because handler and generator do not exist.

- [ ] Implement `POST /api/v1/compass` with:

  - `model: process.env.OPENAI_MODEL ?? "gpt-5.6-sol"`;
  - Responses API;
  - `store: false`;
  - `reasoning: { effort: "medium" }`;
  - strict `text.format` JSON Schema with `additionalProperties: false`;
  - `omni-moderation-latest` before synthesis;
  - HMAC `safety_identifier` derived from the random install identifier;
  - timeout and bounded output;
  - fixed instructions;
  - no tools;
  - no request-body or provider-payload logs.

- [ ] Post-validate candidate, evidence, and metric subsets. Safety copy is deterministic application copy.
- [ ] Environment names:

  ```text
  OPENAI_API_KEY=
  OPENAI_MODEL=gpt-5.6-sol
  SAFETY_HMAC_SECRET=
  AI_ENABLED=true
  ```

- [ ] Keep rate limiting documented for the hosting layer; do not pretend an embedded iOS token is authentication.
- [ ] Run:

  ```bash
  npm test
  npm run typecheck
  ```

  Expected: all backend tests and type checks pass.

- [ ] Commit:

  ```bash
  git add backend
  git commit -m "feat: add secure GPT-5.6 Compass endpoint"
  ```

## Task 6: Build the Reflect-tab Compass Loop experience

**Files:**

- Create: `LifeCompass/Features/Reflection/CompassLoopViewModel.swift`
- Create: `LifeCompass/Features/Reflection/CompassLoopSection.swift`
- Create: `LifeCompass/Features/Reflection/CompassLoopSheets.swift`
- Create: `LifeCompassTests/CompassLoopViewModelTests.swift`
- Modify: `LifeCompass/Features/Reflection/ReflectionView.swift`
- Modify: `LifeCompass/App/LifeCompassApp.swift`

- [ ] Add view-model tests for phase precedence and actions:

  ```swift
  func testFollowUpDueTakesPrecedenceOverActiveDraftAndReady()
  func testActiveExperimentTakesPrecedenceOverPendingDraft()
  func testGenerationRequiresExplicitPreparedConsent()
  func testFailurePreservesReflectionAndOffersRetryAndFallback()
  func testApprovalAndFollowUpSheetStateDismissOnlyAfterSuccessfulSave()
  ```

- [ ] Run `xcodegen generate`, then the red compile gate; expect missing view-model symbols.
- [ ] Keep `ReflectionView` as the feature shell in this order:

  1. header;
  2. follow-up due or active experiment;
  3. factual weekly evidence;
  4. reflection prompts;
  5. save;
  6. explicit “Find one useful experiment” action;
  7. Compass Loop result.

- [ ] Use one item-driven sheet:

  ```swift
  enum CompassLoopSheet: Identifiable {
      case evidence(CompassEvidenceDisplay)
      case approval(GeneratedCompass.ID)
      case followUp(CompassExperiment.ID)
      case history
  }
  ```

- [ ] Render required states:

  - ready;
  - loading with a layout-preserving redacted card;
  - sparse with exact missing-evidence guidance and reflection-only path;
  - proposal with one hypothesis, confidence text, 2–4 evidence items, and counter-signal;
  - error with Retry and Use Simple Plan;
  - clearly labeled local/demo fallback;
  - approval editor;
  - active day X of 7 with adherence dots and cancel;
  - deterministic follow-up;
  - completed Personal Operating Manual learning.

- [ ] Remove the no-op Past button or wire it to real Compass history.
- [ ] Correct the current misleading weekly-summary labels.
- [ ] Give all reflection fields real accessibility labels and surface save errors instead of `try?`.
- [ ] Accessibility:

  - 44×44 targets;
  - evidence cards combine children into meaningful labels;
  - baseline/follow-up/change described in text, not color alone;
  - custom serif metrics scale with Dynamic Type;
  - rows stack at accessibility sizes;
  - reduced motion respected;
  - focus and announcements move to generated, error, and sheet-title states.

- [ ] Add previews for loading, sparse, proposal, error, fallback, active, follow-up, and completed states.
- [ ] Run green compile and runtime tests when a Simulator is available.
- [ ] Commit:

  ```bash
  git add LifeCompass/Features/Reflection LifeCompass/App \
    LifeCompassTests/CompassLoopViewModelTests.swift
  git commit -m "feat: add the Compass Loop reflection experience"
  ```

## Task 7: Create a deterministic judge persona and outage-safe demo

**Files:**

- Create: `LifeCompass/Services/CompassDemoDataService.swift`
- Create: `LifeCompass/Resources/CompassDemoResponse.json`
- Create: `LifeCompassTests/CompassDemoDataServiceTests.swift`
- Modify: `LifeCompass/Services/SampleDataService.swift`
- Modify: `LifeCompass/App/LifeCompassApp.swift`
- Modify: `LifeCompass/Features/Settings/SettingsView.swift`

- [ ] Add demo tests:

  ```swift
  func testBeforePhaseSeedsTwentyOneDeterministicDaysWithCounterEvidence()
  func testProposalReadyPhaseMatchesBundledValidatedRequestAndResponse()
  func testFollowUpDuePhaseProducesStablePromisingVerdict()
  func testDemoResetDeletesOnlyDemoOwnedRecords()
  func testDemoSeedingIsIdempotent()
  ```

- [ ] Run `xcodegen generate`, then the red compile gate; expect missing demo service.
- [ ] Implement phases:

  ```swift
  enum CompassDemoPhase: String {
      case before
      case proposalReady
      case followUpDue
  }
  ```

- [ ] Support launch arguments:

  ```text
  -CompassDemoMode
  -CompassDemoPhase before|proposalReady|followUpDue
  ```

- [ ] Seed a frozen 21–28-day knowledge-worker persona with:

  - at least eight valid stress days;
  - at least three outdoor and three comparison days;
  - visible counter-evidence;
  - a short non-clinical reflection;
  - an active experiment and five opportunities in the follow-up phase;
  - stable baseline, experiment means, adherence, and verdict.

- [ ] Add a demo client conforming to `CompassGenerating` that optionally delays, validates the bundled exact-packet response, and labels it “Demo fallback — live AI unavailable.”
- [ ] Try live first when a valid backend endpoint exists. Disable repeated taps and preserve the last validated draft.
- [ ] Demo reset removes only records carrying stable demo identifiers; never call destructive all-user reset.
- [ ] Run green compile and focused runtime tests when a Simulator is available.
- [ ] Commit:

  ```bash
  git add LifeCompass/Services/CompassDemoDataService.swift \
    LifeCompass/Resources/CompassDemoResponse.json \
    LifeCompass/Services/SampleDataService.swift \
    LifeCompass/App/LifeCompassApp.swift \
    LifeCompass/Features/Settings/SettingsView.swift \
    LifeCompassTests/CompassDemoDataServiceTests.swift
  git commit -m "feat: add deterministic judge demo"
  ```

## Task 8: Package, evaluate, and verify the submission

**Files:**

- Create: `README.md`
- Create: `docs/ARCHITECTURE.md`
- Create: `docs/PRIVACY_AND_SAFETY.md`
- Create: `docs/EVALS.md`
- Create: `docs/DEMO_SCRIPT.md`
- Modify: `BUILD_WEEK.md`

- [ ] Document:

  - baseline vs Build Week work;
  - judge run path without an API key;
  - backend setup and environment variables;
  - GPT-5.6 role and deterministic local role;
  - consent and data minimization;
  - model limitations and non-clinical boundary;
  - fallback labels;
  - tests and security scans;
  - Codex contribution and where the `/feedback` session identifier is recorded.

- [ ] Add golden request/response fixtures and eval cases for:

  - eligible evidence;
  - sparse evidence;
  - contradictory evidence;
  - prompt injection in reflection text;
  - self-harm safety redirect;
  - unknown evidence citation;
  - malformed structured output;
  - missed experiment;
  - insufficient follow-up;
  - promising and not-supported verdicts.

- [ ] Run all automated checks:

  ```bash
  cd backend && npm test && npm run typecheck
  xcodebuild -project LifeCompass.xcodeproj -scheme LifeCompass \
    -destination 'generic/platform=iOS Simulator' build-for-testing
  ```

- [ ] Once a Simulator is booted, run:

  ```bash
  xcodebuild test -project LifeCompass.xcodeproj -scheme LifeCompass \
    -destination 'platform=iOS Simulator,id=<BOOTED_SIMULATOR_UDID>'
  ```

- [ ] Build the app, then inspect source and artifacts:

  ```bash
  rg -n 'OpenAIAPIKey|OPENAI_API_KEY|api\\.openai\\.com|Authorization: Bearer|sk-[A-Za-z0-9_-]{16,}' \
    LifeCompass LifeCompassTests project.yml LifeCompass.xcodeproj Config
  plutil -p '<BUILT_APP_PATH>/Info.plist' | rg 'OpenAI|APIKey|Bearer|sk-'
  strings '<BUILT_APP_PATH>/LifeCompass' | rg 'api\\.openai\\.com|Authorization: Bearer|sk-[A-Za-z0-9_-]{16,}'
  ```

  Expected: no secret or direct-provider matches in the iOS app.

- [ ] Visually verify both themes, large Dynamic Type, Reduce Motion, and the complete demo phases. Confirm no runtime or console errors.
- [ ] Rehearse the complete flow under three minutes and an outage flow with honest fallback labeling.
- [ ] Run plan self-review:

  ```bash
  rg -n 'T[B]D|T[O]DO|F[I]XME|PLACEH[O]LDER|later dec[i]de|to be dec[i]ded' \
    docs/superpowers/plans/2026-07-16-compass-loop.md
  git diff --check
  ```

  Expected: placeholder scan returns no matches; diff check is clean.

- [ ] Request a focused code review, resolve all P0/P1 issues, and rerun the full verification suite.
- [ ] Commit:

  ```bash
  git add README.md BUILD_WEEK.md docs
  git commit -m "docs: package LifeCompass Build Week submission"
  ```

## Completion Gate

The feature is complete only when:

- the source and built app contain no OpenAI secret or direct provider call;
- all backend tests and type checks pass;
- iOS builds for testing;
- the full iOS XCTest suite passes on a booted Simulator;
- Compass Loop supports sparse, live, fallback, proposal, approval, active, follow-up, and learned states;
- every displayed evidence chip maps to a real local record;
- the judge persona is deterministic and resettable without deleting user data;
- the live request requires explicit consent and no user API key;
- the follow-up verdict is deterministic and the AI cannot override it;
- privacy, limitations, setup, evals, and demo instructions are documented;
- the app is visually verified at judge-relevant sizes and accessibility settings;
- the existing exposed OpenAI key has been rotated by the user before any distribution.
