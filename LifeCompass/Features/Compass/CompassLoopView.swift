import SwiftData
import SwiftUI

struct CompassLoopView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @Query(sort: \DailyLog.date, order: .reverse) private var logs: [DailyLog]
    @Query(sort: \GeneratedCompass.generatedAt, order: .reverse) private var drafts: [GeneratedCompass]
    @Query(sort: \CompassExperiment.createdAt, order: .reverse) private var experiments: [CompassExperiment]
    @Query(sort: \CompassLearning.createdAt, order: .reverse) private var learnings: [CompassLearning]
    @Query(sort: \HabitCompletion.date, order: .reverse) private var completions: [HabitCompletion]
    @Query(sort: \Reflection.createdAt, order: .reverse) private var reflections: [Reflection]

    @State private var consentApproved = false
    @State private var includeReflection = false
    @State private var refreshToken = UUID()
    @State private var generationTask: Task<Void, Never>?
    @StateObject private var coordinator: CompassCoordinator

    init() {
        _coordinator = StateObject(wrappedValue: CompassCoordinator.live())
    }

    private var window: DateInterval {
        let calendar = Calendar.current
        let end = calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: .now)) ?? .now
        let start = calendar.date(byAdding: .day, value: -28, to: end) ?? end
        return DateInterval(start: start, end: end)
    }

    private var candidate: PatternCandidate {
        CompassLoopEngine.outdoorTimeStressCandidate(from: logs, window: window)
    }

    private var activeExperiment: CompassExperiment? {
        experiments.first(where: \.isActive)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: NorthSpacing.md) {
                appBar
                content
            }
            .padding(.horizontal, NorthSpacing.lg)
            .padding(.bottom, NorthSpacing.xxl)
        }
        .scrollIndicators(.hidden)
        .navigationBarHidden(true)
        .screenBackground()
        .id(refreshToken)
        .onDisappear {
            generationTask?.cancel()
        }
    }

    private var appBar: some View {
        HStack {
            NorthIconButton(systemImage: "xmark", accessibilityLabel: "Close Compass Loop") {
                dismiss()
            }
            Spacer()
            VStack(spacing: 2) {
                Eyebrow(text: "Compass Loop")
                Text(sectionTitle)
                    .font(.serif(18))
                    .foregroundStyle(AppColors.textPrimary)
            }
            Spacer()
            Color.clear.frame(width: 44, height: 44)
        }
        .padding(.top, NorthSpacing.xs)
    }

    @ViewBuilder
    private var content: some View {
        if let activeExperiment {
            CompassActiveExperimentView(
                experiment: activeExperiment,
                followUp: CompassLoopEngine.followUp(
                    for: activeExperiment.evaluationInput,
                    logs: logs,
                    completions: completions
                )
            ) {
                refreshToken = UUID()
            }
        } else if let draft = drafts.first {
            CompassDraftView(draft: draft) {
                refreshToken = UUID()
            }
        } else if let learning = learnings.first {
            learningView(learning)
        } else {
            CompassEvidenceView(
                candidate: candidate,
                validation: CompassLoopEngine.validateEvidence(for: candidate),
                approved: $consentApproved,
                includeReflection: $includeReflection,
                reflectionAvailable: reflections.first != nil,
                backendConfigured: coordinator.isConfigured,
                generationState: coordinator.state,
                onGenerate: generateLiveCompass,
                onRetry: retryLiveCompass,
                onCreateFallback: createPrivateFallback
            )
        }
    }

    private var sectionTitle: String {
        if activeExperiment != nil { return "Experiment" }
        if !drafts.isEmpty { return "Hypothesis" }
        if !learnings.isEmpty { return "Learning" }
        return "Evidence"
    }

    private func learningView(_ learning: CompassLearning) -> some View {
        let presentation = NorthPresentation.verdict(learning.verdict)
        return VStack(alignment: .leading, spacing: NorthSpacing.md) {
            NorthPageHeader(
                eyebrow: "Compass Loop · Tested lesson",
                title: AttributedString(learning.title),
                detail: learning.summary
            )
            VStack(alignment: .leading, spacing: NorthSpacing.md) {
                NorthStatusPill(
                    title: presentation.title,
                    symbol: presentation.symbol,
                    role: presentation.role
                )
                Text(presentation.detail)
                    .font(.serif(20))
                    .foregroundStyle(AppColors.textPrimary)
                HStack(spacing: NorthSpacing.sm) {
                    learningMetric("Baseline", learning.baselineMean, learning.baselineSampleCount)
                    learningMetric("Experiment", learning.experimentMean, learning.experimentSampleCount)
                }
                Text("Decision: \(decisionTitle(learning.decision)) · \(Int((learning.adherenceRate * 100).rounded()))% adherence")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(AppColors.textSecondaryStrong)
            }
            .padding(NorthSpacing.lg)
            .northCard(.learning)
        }
    }

    private func learningMetric(_ title: String, _ mean: Double?, _ count: Int) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Eyebrow(text: title)
            Text(mean?.formatted(.number.precision(.fractionLength(1))) ?? "—")
                .font(.serif(26))
                .foregroundStyle(AppColors.textPrimary)
            Text("\(count) days")
                .font(.system(size: 10))
                .foregroundStyle(AppColors.textTertiary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func decisionTitle(_ decision: ExperimentDecision) -> String {
        switch decision {
        case .keep: "Keep"
        case .tweak: "Tweak"
        case .collectMore: "Collect more"
        case .stop: "Stop"
        }
    }

    private func createPrivateFallback() {
        do {
            let preparation = try makePreparation()
            if coordinator.useLocalFallback(preparation: preparation, in: modelContext) != nil {
                Haptics.success()
                refreshToken = UUID()
            }
        } catch {
            coordinator.showFailure(.invalidRequest)
        }
    }

    private func generateLiveCompass() {
        do {
            let preparation = try makePreparation()
            generationTask?.cancel()
            generationTask = Task { @MainActor in
                let draft = await coordinator.generate(
                    preparation: preparation,
                    consentApproved: consentApproved,
                    in: modelContext
                )
                guard !Task.isCancelled, draft != nil else { return }
                Haptics.success()
                refreshToken = UUID()
            }
        } catch {
            coordinator.showFailure(.invalidRequest)
        }
    }

    private func retryLiveCompass() {
        generationTask?.cancel()
        generationTask = Task { @MainActor in
            let draft = await coordinator.retry(in: modelContext)
            guard !Task.isCancelled, draft != nil else { return }
            Haptics.success()
            refreshToken = UUID()
        }
    }

    private func makePreparation() throws -> CompassPreparation {
        try coordinator.prepare(
            candidate: candidate,
            logs: logs,
            reflection: reflections.first,
            includeReflection: includeReflection
        )
    }
}
