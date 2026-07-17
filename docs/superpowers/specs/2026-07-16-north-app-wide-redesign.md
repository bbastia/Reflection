# LifeCompass “North” App-Wide Redesign Specification

**Status:** Approved design direction; implementation not yet started  
**Date:** 2026-07-16  
**Source artifact:** `iOS App Premium Redesign.zip` supplied by the product owner  
**Target:** Native SwiftUI application on branch `feat/compass-loop`

## 1. Objective

Transform the complete LifeCompass application into the supplied “North” experience: a calm, luminous, dark-first personal reflection product with a polished light equivalent. The redesign must make the Compass Loop’s evidence, privacy, experiment, and learning lifecycle immediately understandable without weakening existing native behavior, accessibility, persistence, or security.

“North” is the design-system name. The customer-facing product name remains **LifeCompass**.

## 2. Product Principles

1. **Reflection before decoration.** Each screen should help the user understand their current state or take one meaningful next action.
2. **Evidence before AI prose.** Deterministic facts, counter-signals, and privacy boundaries appear before a generated hypothesis.
3. **One calm hierarchy.** Every surface uses the same typographic, spacing, card, control, and navigation language.
4. **Native and adaptive.** The mockups guide hierarchy and art direction, not fixed pixel dimensions.
5. **Trust is visible.** Consent, local computation, transmitted fields, uncertainty, and experiment status are explicit.
6. **Accessibility is part of the aesthetic.** Dynamic Type, contrast, VoiceOver, reduced motion, and touch targets are acceptance requirements.

## 3. Scope

The redesign covers every existing application surface:

- Onboarding
- Today / Home
- Compass Loop and every lifecycle state
- Goals list, goal detail, and goal creation
- Habits list, habit detail, and habit creation/editing
- Daily check-in
- Weekly reflection
- Insights
- Quick Add
- Settings
- Main floating tab navigation
- Shared loading, empty, error, confirmation, disabled, and destructive states

The redesign does **not** change the underlying product rules, backend contract, SwiftData ownership, deterministic evidence calculations, or security boundary except where a small view-facing adapter is needed.

## 4. Visual Direction

### 4.1 Dark theme

The primary presentation follows the supplied North mockups:

- Near-black ink-navy page background
- Deep navy elevated cards with restrained blue-gray borders
- Luminous blue for primary navigation, focus, and high-priority actions
- Soft editorial serif headings paired with compact system sans-serif data and controls
- Sparse shadows and glows reserved for elevation and the central action button
- Category accents used semantically, not as general decoration

### 4.2 Light theme

The light equivalent preserves the same hierarchy and geometry:

- Warm paper background rather than pure white
- Cream elevated surfaces with ink-brown primary text
- Muted editorial versions of the category colors
- Lower shadow opacity and slightly stronger structural borders
- No separate layout or component fork

The user may choose System, Light, or Dark in Settings. The default remains System.

### 4.3 Semantic color roles

- **Navigation / primary action:** luminous blue
- **Health:** coral
- **Money:** mint
- **Mind:** lavender
- **Growth:** amber
- **Relationships:** rose
- **Success / supported:** mint
- **Warning / counter-signal:** amber
- **Destructive / unsupported:** coral
- **Neutral / inconclusive:** subdued blue-gray

Color is never the only carrier of state.

## 5. Shared Design System

The implementation will consolidate styling into semantic tokens and reusable SwiftUI primitives.

### 5.1 Tokens

- Background, surface, elevated surface, overlay, divider, and focus-ring colors
- Primary, secondary, tertiary, disabled, inverse, success, warning, and destructive text/action colors
- Category palettes with strong and soft variants
- Type scale for display, title, section title, body, label, eyebrow, numeric, and caption roles
- Spacing scale based on a 4-point rhythm
- Radius scale for controls, cards, sheets, and floating navigation
- Border, shadow, glow, and material recipes
- Standard animation durations and easing

### 5.2 Components

- North app bar and editorial page header
- North card variants: standard, elevated, evidence, warning, learning, and interactive
- Primary, secondary, tertiary, icon, destructive, and floating action buttons
- Segmented control and filter chips
- Form field, multiline reflection field, menu field, picker card, toggle row, and validation message
- Status, category, evidence, source, and decision pills
- Progress ring, thin progress bar, metric cell, heatmap cell, and comparison bar
- Empty, loading, inline error, full-screen error, success, and privacy disclosure states
- Floating tab bar with central Quick Add action

Components must use semantic input such as `role`, `category`, or `status`; feature screens should not repeat raw colors, shadows, or corner radii.

## 6. Navigation and Global Layout

The existing four-tab structure remains:

1. Today
2. Goals
3. Reflect
4. Insights

A raised central Quick Add button opens a native sheet for Habit, Goal, or Check-in creation. The bar floats above content and respects the safe area. The selected tab receives a contained blue-highlight treatment; inactive tabs remain legible but quiet.

Navigation stacks, sheets, alerts, and deep links remain native. Custom chrome must not obscure swipe-back behavior, keyboards, home indicators, or Dynamic Type content.

## 7. Screen Specifications

### 7.1 Onboarding

- Present LifeCompass as a private system for noticing patterns and testing small changes.
- Use the luminous compass illustration and progressive editorial copy from the redesign direction.
- Explain local-first analysis and explicit consent before the final action.
- Preserve the current paged flow and completion persistence.

### 7.2 Today

- Lead with date, contextual greeting, and a restrained notification/settings action.
- Show a Life Balance hero with one primary progress ring and category summaries.
- Place the Compass Loop invitation directly after the hero when evidence or an experiment warrants attention.
- Show today’s habits and actions as a scannable plan with tactile completion.
- Keep a quiet local insight and quick check-in entry points below the plan.
- Empty Today state guides the user to create one goal without looking incomplete.

### 7.3 Compass Loop

The flow is a state-driven native experience rather than one long generic form.

#### Evidence states

- **Insufficient evidence:** explain what records are needed and show progress toward eligibility.
- **Evidence ready:** show the signal, sample counts, deterministic comparison, evidence identifiers, and at least one counter-signal.
- **Privacy review:** list exactly what leaves the phone and what is excluded; require explicit approval.
- **Generating:** show bounded progress language without implying background completion.
- **Failure:** preserve local evidence and provide retry or exit without losing state.

#### Proposal and experiment states

- Present generated wording as a hypothesis, never a fact.
- Make the experiment plan editable before activation.
- Clearly display duration, action, reminder schedule, outcome metric, minimum adherence, and meaningful-change threshold.
- Prevent a second active experiment and explain why.
- Show active progress by day, completion opportunities, outcome coverage, and remaining review date.

#### Follow-up states

- Show baseline and experiment-period metrics with deterministic verdict reasoning.
- Support Promising, Not Supported, and Inconclusive outcomes.
- Let the user Keep, Tweak, Collect More, or Stop when allowed by the domain rules.
- Save the resulting Compass Learning and clearly show whether a linked habit was created.
- Expose prior tested lessons from Insights and relevant habit details.

All language uses association and uncertainty terms. No causal, clinical, diagnostic, or guaranteed claim is permitted.

### 7.4 Goals

- Show active and completed counts above an editorial “Your goals” title.
- Retain All, Active, and Done filters.
- Feature the most important active goal with a larger progress presentation.
- Use compact supporting goal cards with category, progress, metric, status, and hierarchy context.
- Preserve custom goals, nested goals, completion, deletion, and all existing calculations.

### 7.5 Goal Detail

- Lead with category, title, status, current value, target, deadline, and progress ring.
- Preserve breadcrumbs and sub-goal relationships.
- Group progress breakdown, atomic actions, chart history, and sub-goals into distinct North cards.
- Keep edit, completion, promotion, and deletion actions discoverable without making destructive actions visually dominant.

### 7.6 Goal Creation

- Use a staged visual hierarchy within the existing form: identity, category, goal level, target, timing, atomic habits, and notes.
- Preserve all current goal types, preferred units, parent selection, suggestions, validation, and persistence.
- Keep the save action reachable when the keyboard is displayed.

### 7.7 Habits

- Use a clear routine-oriented list with All, Active, and Archived filters.
- Show time, schedule, category, linked goal, and today’s completion state.
- Visually mark habits originating from a Compass experiment and link to their evidence-backed learning.
- Preserve routine grouping, archive behavior, notifications, and completion toggling.

### 7.8 Habit Detail and Editor

- Habit detail shows weekly adherence, schedule, heatmap, recent history, linked goal, and Compass provenance when present.
- Habit creation/editing preserves category, routine tag, time, weekdays, linked goal, notification permission, and validation.
- Permission-denied states remain actionable and accurate.

### 7.9 Daily Check-in

- Present category and metric selection as calm, touch-friendly controls.
- Make mood/stress value entry expressive but precise and VoiceOver adjustable.
- Keep note entry optional and clarify when journal text is local-only.
- Preserve goal linking, same-day actions, supported log types, and validation.

### 7.10 Weekly Reflection

- Use the redesign’s “A gentle weekly reset” hierarchy.
- Show reflection streak and concise Best Week / Needs Attention summaries.
- Present Wins, Friction, and Next Focus as numbered editorial cards.
- Preserve loading and editing of the current week’s reflection.
- Clearly confirm successful saving without blocking continued editing.

### 7.11 Insights

- Lead with monthly Life Balance and category comparisons.
- Retain meaningful summary metrics, atomic momentum heatmap, and weekly habit adherence.
- Prioritize tested Compass lessons over generic generated observations.
- Each tested lesson links its hypothesis, outcome, decision, evidence summary, and resulting habit where applicable.
- Charts receive accessible text summaries and do not rely solely on visual geometry.

### 7.12 Quick Add

- Keep the native bottom sheet and three focused choices: Habit, Goal, Check-in.
- Use category-aware icons and concise descriptions.
- Support larger text without truncating actions.

### 7.13 Settings

- Extend North to profile, appearance, units, notifications, Compass intelligence, privacy, sample data, reset, and app information.
- Keep System, Light, and Dark previews.
- Explain the AI backend and consent boundary accurately.
- Keep reset and other destructive operations separated and confirmed.

## 8. State and Data Boundaries

- SwiftData remains the durable local source of truth.
- Existing models and coordinators remain authoritative for Compass lifecycle transitions.
- Views derive presentation state from persisted data; they do not recreate experiment business rules.
- Deterministic metrics remain local and authoritative.
- Generated text remains non-authoritative and request-scoped.
- No model request occurs before explicit user consent.
- Reflection text remains excluded by default unless the existing bounded opt-in contract is used.
- Existing security scans and backend validation remain required release gates.

## 9. Interaction and Motion

- Standard state transition: 180–220 ms ease-in-out.
- Card entrance or major confirmation: up to 300 ms with restrained spring behavior.
- Haptics only for tab changes, completion, save success, experiment activation, and destructive confirmation.
- No looping ornamental animation.
- Progress animations originate from zero only when first appearing, not on every render.
- Reduced Motion replaces spatial transitions with opacity changes or removes them.

## 10. Accessibility Requirements

- Support Dynamic Type through accessibility sizes for every primary task.
- Minimum 44×44 pt interactive targets.
- VoiceOver names and values for progress rings, charts, heatmaps, evidence markers, segmented controls, and icon-only buttons.
- Adjustable actions for sliders or scales.
- Sufficient contrast in both themes, including disabled and tertiary text.
- Do not encode verdict, category, completion, or selection through color alone.
- Preserve logical focus order and dismissible keyboards.
- Avoid clipped content on the smallest supported iPhone and landscape sheets where applicable.

## 11. Migration Strategy

Implementation should proceed in dependency order:

1. Semantic tokens and shared primitives
2. Global background, navigation, sheets, and app bars
3. Today and Compass Loop
4. Goals and goal detail
5. Reflection and Insights
6. Habits and check-in
7. Creation/editing forms, Settings, and Onboarding
8. Empty/error/loading states and accessibility audit
9. Visual regression pass across devices and themes

Each stage must preserve a compiling app. Large screen rewrites should not be mixed with domain-model changes.

## 12. Verification and Acceptance Gates

The redesign is complete only when:

- All existing iOS and backend tests pass.
- The iOS app builds successfully for the Simulator.
- The credential and direct-OpenAI security scan remains clear.
- Every listed screen uses North tokens and shared components with no obvious legacy visual island.
- Dark, light, and system appearances work.
- Key screens are visually checked on at least one small and one large iPhone size.
- Today → Compass Loop → experiment → result → learning → linked habit/Insight can be demonstrated end to end.
- Loading, empty, failure, disabled, success, and destructive states are checked.
- Dynamic Type, VoiceOver labels, contrast, touch targets, and Reduced Motion receive a focused audit.
- Runtime logs show no new layout, persistence, or navigation errors during the primary flow.

## 13. Non-Goals

- Replacing SwiftUI with a web wrapper
- Pixel-for-pixel reproduction of the HTML prototype
- Adding new analytics or third-party design dependencies
- Changing evidence thresholds or backend contracts as part of visual migration
- Introducing social, coaching, diagnostic, or medical features
- Deploying, publishing, or submitting the application without separate authorization

## 14. Approved Decision

The product owner approved:

- A complete app-wide redesign
- A design-system-first implementation
- Dark-first North styling with a polished light equivalent
- Preservation of current Compass Loop behavior and technical boundaries

Implementation planning begins only after this specification is reviewed.
