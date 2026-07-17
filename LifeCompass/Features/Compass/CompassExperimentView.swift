import SwiftData
import SwiftUI

struct CompassDraftView: View {
    @Environment(\.modelContext) private var modelContext

    let draft: GeneratedCompass
    let onApproved: () -> Void

    @State private var title: String
    @State private var cue: String
    @State private var action: String
    @State private var fallback: String
    @State private var notificationOptIn = false
    @State private var isSaving = false
    @State private var errorMessage: String?

    init(draft: GeneratedCompass, onApproved: @escaping () -> Void) {
        self.draft = draft
        self.onApproved = onApproved
        _title = State(initialValue: draft.experimentTitle)
        _cue = State(initialValue: draft.ifCue)
        _action = State(initialValue: draft.thenAction)
        _fallback = State(initialValue: draft.fallback)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: NorthSpacing.md) {
            NorthPageHeader(
                eyebrow: "Compass Loop · Hypothesis",
                title: AttributedString("A small experiment, under your control."),
                detail: "This is a hypothesis, not a conclusion. Edit the plan before you begin."
            )

            VStack(alignment: .leading, spacing: NorthSpacing.sm) {
                HStack {
                    Eyebrow(text: "Hypothesis")
                    Spacer()
                    NorthStatusPill(title: sourceTitle, role: .primary)
                }
                Text(draft.hypothesis)
                    .font(.serif(20))
                    .foregroundStyle(AppColors.textPrimary)
                    .lineSpacing(3)
                EditorialBody(text: draft.caveat, size: 12.5)
            }
            .padding(NorthSpacing.lg)
            .northCard(.evidence)

            VStack(alignment: .leading, spacing: NorthSpacing.md) {
                NorthField(title: "Experiment title", placeholder: "Seven-day experiment", text: $title)
                NorthField(title: "If", placeholder: "After lunch", text: $cue)
                NorthField(title: "Then", placeholder: "Walk outside for 15 minutes", text: $action, axis: .vertical)
                NorthField(title: "Fallback", placeholder: "Stand outside for two minutes", text: $fallback, axis: .vertical)
                Toggle("Remind me at 12:30 PM", isOn: $notificationOptIn)
                    .font(.system(size: 13, weight: .semibold))
                    .tint(AppColors.accent)
            }
            .padding(NorthSpacing.lg)
            .northCard(.elevated)

            if let errorMessage {
                NorthStateCard(
                    eyebrow: "Could not start",
                    title: "Review the experiment plan.",
                    detail: errorMessage,
                    symbol: "exclamationmark.triangle",
                    role: .warning
                )
            }

            PrimaryButton(
                title: isSaving ? "Starting experiment…" : "Start seven-day experiment",
                systemImage: "arrow.right",
                isDisabled: isSaving || !isValid
            ) {
                Task { await approve() }
            }
        }
    }

    private var sourceTitle: String {
        switch draft.source {
        case .live: "GPT-5.6"
        case .demoFallback: "Demo fallback"
        case .localFallback: "Private fallback"
        }
    }

    private var isValid: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
            !cue.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
            !action.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
            !fallback.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    @MainActor
    private func approve() async {
        isSaving = true
        errorMessage = nil
        defer { isSaving = false }

        do {
            _ = try await CompassExperimentCoordinator.approve(
                draft: draft,
                editedPlan: ApprovedCompassPlan(
                    title: title,
                    ifCue: cue,
                    thenAction: action,
                    fallback: fallback,
                    scheduledTimeMinutes: 12 * 60 + 30,
                    weekdayMask: Habit.allDaysMask,
                    notificationOptIn: notificationOptIn,
                    durationDays: 7,
                    plannedOpportunityCount: 7
                ),
                in: modelContext
            )
            Haptics.success()
            onApproved()
        } catch {
            errorMessage = "The plan could not be saved. Make sure no other Compass experiment is active."
        }
    }
}

struct CompassActiveExperimentView: View {
    @Environment(\.modelContext) private var modelContext

    let experiment: CompassExperiment
    let followUp: ExperimentFollowUp
    let onRecorded: () -> Void

    @State private var errorMessage: String?

    var body: some View {
        VStack(alignment: .leading, spacing: NorthSpacing.md) {
            NorthPageHeader(
                eyebrow: "Compass Loop · Experiment",
                title: AttributedString(followUp.reason == .experimentInProgress ? "Your experiment is in motion." : "Your result is ready to review."),
                detail: "\(AppBrand.name) calculates the follow-up locally from your habit completions and stress logs."
            )

            VStack(alignment: .leading, spacing: NorthSpacing.md) {
                HStack {
                    Eyebrow(text: "Seven-day plan")
                    Spacer()
                    NorthStatusPill(
                        title: followUp.reason == .experimentInProgress ? "Active" : "Review",
                        role: followUp.reason == .experimentInProgress ? .primary : .warning
                    )
                }
                Text(experiment.title)
                    .font(.serif(22))
                    .foregroundStyle(AppColors.textPrimary)
                planRow(label: "If", text: experiment.ifCue)
                planRow(label: "Then", text: experiment.thenAction)
                planRow(label: "Fallback", text: experiment.fallback)
                ThinBar(value: followUp.adherenceRate, accent: AppColors.accent, height: 7)
                    .accessibilityLabel("Experiment adherence")
                    .accessibilityValue("\(Int((followUp.adherenceRate * 100).rounded())) percent")
                Text("\(followUp.completedOpportunities) of \(followUp.plannedOpportunities) planned opportunities completed")
                    .font(.system(size: 11))
                    .foregroundStyle(AppColors.textTertiary)
            }
            .padding(NorthSpacing.lg)
            .northCard(.elevated)

            if followUp.reason != .experimentInProgress {
                resultCard
                decisions
            } else {
                NorthStateCard(
                    eyebrow: "Review date",
                    title: experiment.experimentEnd.formatted(date: .abbreviated, time: .omitted),
                    detail: "Keep completing the habit and logging stress. A verdict is not calculated before the experiment ends.",
                    symbol: "calendar"
                )
            }

            if let errorMessage {
                EditorialBody(text: errorMessage, size: 12, color: AppColors.destructive)
            }
        }
    }

    private var resultCard: some View {
        let presentation = NorthPresentation.verdict(followUp.verdict)
        return VStack(alignment: .leading, spacing: NorthSpacing.sm) {
            HStack {
                Eyebrow(text: "Result")
                Spacer()
                NorthStatusPill(title: presentation.title, symbol: presentation.symbol, role: presentation.role)
            }
            Text(presentation.detail)
                .font(.serif(19))
                .foregroundStyle(AppColors.textPrimary)
            HStack(spacing: NorthSpacing.sm) {
                metric(title: "Baseline", mean: followUp.baselineOutcome.mean, count: followUp.baselineOutcome.sampleCount)
                metric(title: "Experiment", mean: followUp.experimentOutcome.mean, count: followUp.experimentOutcome.sampleCount)
            }
        }
        .padding(NorthSpacing.lg)
        .northCard(followUp.verdict == .promising ? .learning : .standard)
    }

    private var decisions: some View {
        VStack(alignment: .leading, spacing: NorthSpacing.sm) {
            NorthSectionHeader(title: "What do you want to do?")
            HStack(spacing: NorthSpacing.xs) {
                decisionButton("Keep", .keep)
                decisionButton("Collect more", .collectMore)
            }
            HStack(spacing: NorthSpacing.xs) {
                decisionButton("Tweak", .tweak)
                decisionButton("Stop", .stop)
            }
        }
    }

    private func decisionButton(_ title: String, _ decision: ExperimentDecision) -> some View {
        Button {
            record(decision)
        } label: {
            Text(title)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(AppColors.textPrimary)
                .frame(maxWidth: .infinity, minHeight: 44)
                .northCard(.interactive, cornerRadius: NorthRadius.control)
        }
        .buttonStyle(.plain)
    }

    private func planRow(label: String, text: String) -> some View {
        HStack(alignment: .top, spacing: NorthSpacing.sm) {
            Text(label.uppercased())
                .font(.system(size: 9.5, weight: .semibold))
                .tracking(1)
                .foregroundStyle(AppColors.accent)
                .frame(width: 54, alignment: .leading)
            Text(text)
                .font(.system(size: 13))
                .foregroundStyle(AppColors.textSecondaryStrong)
        }
    }

    private func metric(title: String, mean: Double?, count: Int) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Eyebrow(text: title)
            Text(mean?.formatted(.number.precision(.fractionLength(1))) ?? "—")
                .font(.serif(25))
                .foregroundStyle(AppColors.textPrimary)
            Text("\(count) days")
                .font(.system(size: 10))
                .foregroundStyle(AppColors.textTertiary)
        }
        .padding(NorthSpacing.sm)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: NorthRadius.control, style: .continuous)
                .fill(AppColors.textPrimary.opacity(0.035))
        )
    }

    private func record(_ decision: ExperimentDecision) {
        do {
            _ = try CompassExperimentCoordinator.recordDecision(
                decision,
                followUp: followUp,
                for: experiment,
                in: modelContext
            )
            Haptics.success()
            onRecorded()
        } catch {
            errorMessage = "The decision could not be recorded. Your experiment data is unchanged."
        }
    }
}
