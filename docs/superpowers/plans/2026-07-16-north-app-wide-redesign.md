# LifeCompass North App-Wide Redesign Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Implement the approved North design across every native LifeCompass screen while preserving SwiftData, Compass Loop, notification, security, and backend contracts.

**Architecture:** Add semantic presentation helpers, tokens, and shared SwiftUI primitives first. Migrate features in dependency order, with domain calculations and lifecycle transitions remaining inside existing engines and coordinators rather than being duplicated in views.

**Tech Stack:** Swift 5.9, SwiftUI, SwiftData, Charts, XCTest, XcodeGen, iOS 17, Node.js 24, TypeScript, Vitest.

---

## Global Constraints

- Work only on `feat/compass-loop` in `.worktrees/compass-loop`.
- Do not stage or modify `LifeCompass 2.xcodeproj/` or `LifeCompass 3.xcodeproj/`.
- Use `/Users/biswajitbastia/Downloads/iOS App Premium Redesign1.zip` as the visual source. Its core design files are byte-identical to the archive already reviewed.
- Preserve all models, thresholds, persistence rules, backend contracts, notifications, and consent requirements.
- Never read, print, copy, or commit secrets.
- Support System, Light, and Dark; default to System.
- Run `xcodegen generate` after adding or deleting Swift files.
- Keep every task compiling and commit it independently.

## Target File Structure

- `LifeCompass/Services/NorthPresentation.swift`: pure display descriptors and accessibility summaries.
- `LifeCompass/Components/NorthControls.swift`: segmented controls, pills, fields, icon buttons, and comparison bars.
- `LifeCompass/Components/NorthPage.swift`: app bars, headers, sections, and state containers.
- `LifeCompass/Features/Compass/CompassLoopView.swift`: state-driven Compass container.
- `LifeCompass/Features/Compass/CompassEvidenceView.swift`: evidence, consent, generation, and error states.
- `LifeCompass/Features/Compass/CompassExperimentView.swift`: draft, active, follow-up, and learning states.
- `LifeCompassTests/NorthPresentationTests.swift`: deterministic presentation tests.

## Task 1: Add semantic presentation contracts

**Files:**

- Create: `LifeCompass/Services/NorthPresentation.swift`
- Create: `LifeCompassTests/NorthPresentationTests.swift`
- Modify: `project.yml`

- [ ] **Step 1: Write failing tests**

```swift
import XCTest
@testable import LifeCompass

final class NorthPresentationTests: XCTestCase {
    func testVerdictCopyPreservesUncertainty() {
        XCTAssertEqual(NorthPresentation.verdict(.promising).title, "Promising")
        XCTAssertTrue(NorthPresentation.verdict(.promising).detail.contains("may"))
        XCTAssertEqual(NorthPresentation.verdict(.notSupported).title, "Not supported")
        XCTAssertEqual(NorthPresentation.verdict(.inconclusive).title, "Inconclusive")
    }

    func testEvidenceProgressClampsAtOne() {
        let value = NorthPresentation.evidenceProgress(total: 12, required: 8)
        XCTAssertEqual(value.fraction, 1)
        XCTAssertEqual(value.accessibilityValue, "12 of 8 required days")
    }

    func testCategorySummaryNamesAllValues() {
        let text = NorthPresentation.categorySummary([.health: 0.4, .money: 0.5, .mind: 0.6])
        XCTAssertTrue(text.contains("Health 40 percent"))
        XCTAssertTrue(text.contains("Money 50 percent"))
        XCTAssertTrue(text.contains("Mind 60 percent"))
    }
}
```

- [ ] **Step 2: Run the red test**

```bash
xcodegen generate
xcodebuild test -project LifeCompass.xcodeproj -scheme LifeCompass \
  -destination 'platform=iOS Simulator,name=iPhone 16 Pro' \
  -only-testing:LifeCompassTests/NorthPresentationTests
```

Expected: compilation fails because `NorthPresentation` is missing.

- [ ] **Step 3: Implement the API**

```swift
enum NorthSemanticRole: Equatable { case primary, success, warning, destructive, neutral }

struct NorthVerdictPresentation: Equatable {
    let title: String
    let detail: String
    let symbol: String
    let role: NorthSemanticRole
}

struct NorthProgressPresentation: Equatable {
    let fraction: Double
    let accessibilityValue: String
}

enum NorthPresentation {
    static func verdict(_ verdict: ExperimentVerdict) -> NorthVerdictPresentation
    static func evidenceProgress(total: Int, required: Int) -> NorthProgressPresentation
    static func categorySummary(_ values: [GoalCategory: Double]) -> String
}
```

Use only uncertain, non-causal language.

- [ ] **Step 4: Run the test and compile gate**

```bash
xcodebuild test -project LifeCompass.xcodeproj -scheme LifeCompass \
  -destination 'platform=iOS Simulator,name=iPhone 16 Pro' \
  -only-testing:LifeCompassTests/NorthPresentationTests
xcodebuild build-for-testing -project LifeCompass.xcodeproj -scheme LifeCompass \
  -destination 'generic/platform=iOS Simulator'
```

- [ ] **Step 5: Commit**

```bash
git add LifeCompass/Services/NorthPresentation.swift LifeCompassTests/NorthPresentationTests.swift project.yml LifeCompass.xcodeproj
git commit -m "feat(ui): add North presentation contracts"
```

## Task 2: Build North tokens and shared components

**Files:**

- Modify: `LifeCompass/Theme/AppColors.swift`
- Modify: `LifeCompass/Theme/AppTheme.swift`
- Modify: `LifeCompass/Components/DesignTokens.swift`
- Modify: `LifeCompass/Components/CardStyle.swift`
- Modify: `LifeCompass/Components/PrimaryButton.swift`
- Modify: `LifeCompass/Components/ProgressRingView.swift`
- Create: `LifeCompass/Components/NorthControls.swift`
- Create: `LifeCompass/Components/NorthPage.swift`

- [ ] **Step 1: Add semantic tokens**

```swift
enum NorthSpacing {
    static let xxs: CGFloat = 4, xs: CGFloat = 8, sm: CGFloat = 12
    static let md: CGFloat = 16, lg: CGFloat = 20, xl: CGFloat = 24, xxl: CGFloat = 32
}

enum NorthRadius {
    static let control: CGFloat = 14, card: CGFloat = 20, elevated: CGFloat = 24
}

enum NorthMotion {
    static let quick = 0.18, standard = 0.22, emphasis = 0.30
}
```

Add semantic palette roles for page, surface, elevated surface, interactive surface, divider, focus, primary action, success, warning, destructive, and three text levels. Keep legacy aliases only until migration completes.

- [ ] **Step 2: Implement reusable primitives**

```swift
enum NorthCardRole { case standard, elevated, interactive, evidence, warning, learning }
enum NorthButtonRole { case primary, secondary, tertiary, destructive }
struct NorthSegmentedControl<Value: Hashable>: View
struct NorthStatusPill: View
struct NorthIconButton: View
struct NorthField: View
struct NorthComparisonBar: View
struct NorthAppBar: View
struct NorthPageHeader: View
struct NorthSectionHeader: View
struct NorthStateCard: View
```

Every interactive primitive gets a 44-point hit area, explicit disabled treatment, and VoiceOver label.

- [ ] **Step 3: Upgrade progress rendering**

Use `@Environment(\.accessibilityReduceMotion)`, explicit labels/values, and animate only on first display or real data changes.

- [ ] **Step 4: Generate, compile, and commit**

```bash
xcodegen generate
xcodebuild build-for-testing -project LifeCompass.xcodeproj -scheme LifeCompass \
  -destination 'generic/platform=iOS Simulator'
git add LifeCompass/Theme LifeCompass/Components project.yml LifeCompass.xcodeproj
git commit -m "feat(ui): establish North design system"
```

## Task 3: Migrate navigation and Quick Add

**Files:**

- Modify: `LifeCompass/App/LifeCompassApp.swift`
- Modify: `LifeCompass/Features/QuickAdd/QuickAddView.swift`

- [ ] Make System the default without overriding existing stored choices.
- [ ] Rebuild the floating tab bar with a contained blue active state, quiet inactive tabs, safe-area clearance, and luminous central action.
- [ ] Rebuild Quick Add as a native North sheet with Habit, Goal, and Check-in routes unchanged.
- [ ] Compile and manually confirm all tab and sheet routes.

```bash
xcodebuild build-for-testing -project LifeCompass.xcodeproj -scheme LifeCompass \
  -destination 'generic/platform=iOS Simulator'
git add LifeCompass/App/LifeCompassApp.swift LifeCompass/Features/QuickAdd/QuickAddView.swift
git commit -m "feat(ui): migrate North navigation and quick add"
```

## Task 4: Implement the complete Compass Loop UI

**Files:**

- Create: `LifeCompass/Features/Compass/CompassLoopView.swift`
- Create: `LifeCompass/Features/Compass/CompassEvidenceView.swift`
- Create: `LifeCompass/Features/Compass/CompassExperimentView.swift`
- Modify: `LifeCompass/Features/Home/HomeView.swift`
- Modify: `project.yml`

- [ ] **Step 1: Add derived route state**

```swift
enum CompassLoopRoute: Equatable {
    case insufficientEvidence
    case evidenceReady
    case privacyReview
    case generating
    case generationFailure(String)
    case draft(UUID)
    case active(UUID)
    case readyForReview(UUID)
    case learning(UUID)
}
```

Derive it from logs, drafts, experiments, and learnings; never persist navigation state.

- [ ] **Step 2: Build evidence and consent states**

Show deterministic metrics, sample sizes, evidence IDs, a counter-signal, eligibility progress, exact transmitted fields, excluded fields, and a required approval toggle. Preserve local evidence after generation failure.

- [ ] **Step 3: Build experiment states**

Bind editable draft fields to `GeneratedCompass`, approve through `CompassExperimentCoordinator.approve`, show active dates/adherence/outcome coverage, and record the user decision through `CompassExperimentCoordinator.recordDecision`.

- [ ] **Step 4: Add the Today Compass card**

The card represents insufficient evidence, evidence ready, active experiment, ready for review, or latest learning and navigates to `CompassLoopView`.

- [ ] **Step 5: Run Compass verification and commit**

```bash
xcodegen generate
xcodebuild test -project LifeCompass.xcodeproj -scheme LifeCompass \
  -destination 'platform=iOS Simulator,name=iPhone 16 Pro' \
  -only-testing:LifeCompassTests/CompassLoopEngineTests \
  -only-testing:LifeCompassTests/CompassPersistenceTests
git add LifeCompass/Features/Compass LifeCompass/Features/Home/HomeView.swift project.yml LifeCompass.xcodeproj
git commit -m "feat(ui): add North Compass Loop experience"
```

## Task 5: Complete Today

**Files:**

- Modify: `LifeCompass/Features/Home/HomeView.swift`
- Modify: `LifeCompass/Components/CategoryCardView.swift`
- Modify: `LifeCompass/Components/InsightCardView.swift`
- Modify: `LifeCompass/Components/EmptyStateView.swift`

- [ ] Match the North order: date/greeting, Life Balance, Compass card, Today’s Plan, local insight, quick check-ins.
- [ ] Preserve goal creation, completion toggles, habit management, check-ins, local insight, and empty state.
- [ ] Add combined VoiceOver values for Life Balance and every plan row.
- [ ] Run service tests and commit.

```bash
xcodebuild test -project LifeCompass.xcodeproj -scheme LifeCompass \
  -destination 'platform=iOS Simulator,name=iPhone 16 Pro' \
  -only-testing:LifeCompassTests/HabitCompletionServiceTests \
  -only-testing:LifeCompassTests/LocalInsightEngineTests
git add LifeCompass/Features/Home LifeCompass/Components
git commit -m "feat(ui): complete North Today experience"
```

## Task 6: Migrate Goals, Goal Detail, and Goal Creation

**Files:**

- Modify: `LifeCompass/Features/Goals/GoalsView.swift`
- Modify: `LifeCompass/Features/GoalDetail/GoalDetailView.swift`
- Modify: `LifeCompass/Features/CreateGoal/CreateGoalView.swift`
- Modify: `LifeCompass/Components/GoalCardView.swift`

- [ ] Rebuild Goals with counts, editorial title, All/Active/Done control, featured goal, compact rows, and custom-goal CTA.
- [ ] Rebuild Goal Detail with category/status hero, metrics, sub-goals, atomic action, chart, completion, and separated deletion.
- [ ] Rebuild Goal Creation as North form sections while retaining every existing binding and validation rule.
- [ ] Run progress tests and commit.

```bash
xcodebuild test -project LifeCompass.xcodeproj -scheme LifeCompass \
  -destination 'platform=iOS Simulator,name=iPhone 16 Pro' \
  -only-testing:LifeCompassTests/ProgressEngineTests
git add LifeCompass/Features/Goals LifeCompass/Features/GoalDetail LifeCompass/Features/CreateGoal LifeCompass/Components/GoalCardView.swift
git commit -m "feat(ui): migrate North goal journeys"
```

## Task 7: Migrate Reflection and Insights

**Files:**

- Modify: `LifeCompass/Features/Reflection/ReflectionView.swift`
- Modify: `LifeCompass/Features/Dashboard/DashboardView.swift`

- [ ] Build the approved weekly reset hierarchy, streak, Best Week / Needs Attention, and numbered prompt cards.
- [ ] Lead Insights with monthly balance, key metrics, momentum, weekly habits, routine summaries, tested lessons, and local insights.
- [ ] Query `CompassLearning` and show verdict, decision, evidence summary, and linked habit without causal inference.
- [ ] Add textual chart summaries and hide decorative chart cells from VoiceOver.
- [ ] Compile and commit.

```bash
xcodebuild build-for-testing -project LifeCompass.xcodeproj -scheme LifeCompass \
  -destination 'generic/platform=iOS Simulator'
git add LifeCompass/Features/Reflection LifeCompass/Features/Dashboard
git commit -m "feat(ui): migrate North reflection and insights"
```

## Task 8: Migrate Habits and Check-in

**Files:**

- Modify: `LifeCompass/Features/Habits/HabitsListView.swift`
- Modify: `LifeCompass/Features/Habits/HabitDetailView.swift`
- Modify: `LifeCompass/Features/Habits/CreateEditHabitView.swift`
- Modify: `LifeCompass/Features/CheckIn/DailyCheckInView.swift`

- [ ] Rebuild habit list/detail with routine grouping, schedules, adherence, heatmap, history, linked goal, and Compass provenance.
- [ ] Rebuild the editor while retaining category, routine tag, schedule, weekdays, linked goal, notifications, permission state, and validation.
- [ ] Rebuild Check-in controls while retaining every supported log type, note behavior, goal link, action toggle, and validation rule.
- [ ] Run habit tests and commit.

```bash
xcodebuild test -project LifeCompass.xcodeproj -scheme LifeCompass \
  -destination 'platform=iOS Simulator,name=iPhone 16 Pro' \
  -only-testing:LifeCompassTests/HabitCompletionServiceTests
git add LifeCompass/Features/Habits LifeCompass/Features/CheckIn
git commit -m "feat(ui): migrate North habits and check-ins"
```

## Task 9: Migrate Settings and Onboarding

**Files:**

- Modify: `LifeCompass/Features/Settings/SettingsView.swift`
- Modify: `LifeCompass/Features/Onboarding/OnboardingView.swift`

- [ ] Apply North sections, rows, theme previews, notifications, privacy/intelligence disclosure, data controls, alerts, and footer to Settings.
- [ ] Preserve every `@AppStorage` key and reset/notification action.
- [ ] Apply the luminous compass, editorial pages, local-first explanation, dots, and primary action to Onboarding.
- [ ] Verify fresh installs use System and stored appearance choices remain respected.
- [ ] Compile and commit.

```bash
xcodebuild build-for-testing -project LifeCompass.xcodeproj -scheme LifeCompass \
  -destination 'generic/platform=iOS Simulator'
git add LifeCompass/Features/Settings LifeCompass/Features/Onboarding
git commit -m "feat(ui): migrate North settings and onboarding"
```

## Task 10: Remove legacy visual islands and audit states

**Files:**

- Modify: remaining files under `LifeCompass/Components` and `LifeCompass/Features` identified by the scan.

- [ ] Scan repeated feature-level recipes.

```bash
rg -n 'AppColors\.(paper|paperHi|ink|ink2|ink3)|cornerRadius: (12|16|18|22)|\.shadow\(' LifeCompass/Features LifeCompass/Components
```

- [ ] Replace repeated recipes with semantic North roles; compatibility aliases remain only inside theme/component implementation.
- [ ] Audit loading, empty, error, disabled, success, destructive, insufficient-evidence, consent, generation-failure, active-experiment, review, and verdict states.
- [ ] Audit Dynamic Type, VoiceOver, touch targets, contrast, focus order, keyboards, and Reduced Motion.
- [ ] Compile and commit.

```bash
xcodebuild build-for-testing -project LifeCompass.xcodeproj -scheme LifeCompass \
  -destination 'generic/platform=iOS Simulator'
git add LifeCompass
git commit -m "refactor(ui): complete North component migration"
```

## Task 11: Full automated verification

- [ ] Regenerate and run the entire iOS test suite.

```bash
xcodegen generate
xcodebuild test -project LifeCompass.xcodeproj -scheme LifeCompass \
  -destination 'platform=iOS Simulator,name=iPhone 16 Pro'
```

- [ ] Run backend tests and typecheck from `backend/`.

```bash
npm test -- --run
npx tsc --noEmit
```

- [ ] Run the security scan.

```bash
rg -n 'OpenAIAPIKey|OPENAI_API_KEY|api\.openai\.com|Authorization: Bearer|sk-[A-Za-z0-9_-]{16,}' \
  LifeCompass LifeCompassTests project.yml LifeCompass.xcodeproj Config
```

Expected: all tests pass, TypeScript passes, and the security scan has no matches.

## Task 12: Simulator visual QA

- [ ] Check a small supported iPhone and iPhone 16 Pro in Dark, Light, and System.
- [ ] Capture Today, Compass Evidence, Compass Experiment, Goals, Reflection, Insights, Habits, Check-in, Settings, and Onboarding.
- [ ] Exercise Today → evidence → consent → hypothesis → experiment → review → decision → learning → linked habit/Insights.
- [ ] Confirm runtime output has no new SwiftData, navigation, chart, or state-update warnings.
- [ ] Run final repository checks.

```bash
git status --short
git diff --check
git log --oneline --decorate -15
```

Expected: only the two pre-existing untracked duplicate Xcode project directories remain.

## Completion Criteria

- Every app screen visibly uses North in both themes.
- The “North — a calmer, luminous compass” direction is recognizable throughout the native application.
- All existing domain, persistence, notification, backend, and security behavior remains intact.
- The complete Compass lifecycle is usable end to end.
- Automated verification and simulator visual QA pass.
