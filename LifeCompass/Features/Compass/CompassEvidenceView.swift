import SwiftUI

struct CompassEvidenceView: View {
    let candidate: PatternCandidate
    let validation: PatternEvidenceValidation
    @Binding var approved: Bool
    @Binding var includeReflection: Bool
    let reflectionAvailable: Bool
    let backendConfigured: Bool
    let generationState: CompassGenerationState
    let onGenerate: () -> Void
    let onRetry: () -> Void
    let onCreateFallback: () -> Void

    private var totalDays: Int {
        candidate.exposedOutcome.sampleCount + candidate.comparisonOutcome.sampleCount
    }

    private var maximumMean: Double {
        max(candidate.exposedOutcome.mean ?? 0, candidate.comparisonOutcome.mean ?? 0, 10)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: NorthSpacing.md) {
            if validation.isEligible {
                eligibleEvidence
            } else {
                insufficientEvidence
            }
        }
    }

    private var eligibleEvidence: some View {
        VStack(alignment: .leading, spacing: NorthSpacing.md) {
            NorthPageHeader(
                eyebrow: "Compass Loop · Evidence",
                title: headline,
                detail: "Computed on your phone from typed, dated records. Review the signal and its limits before creating a hypothesis."
            )

            VStack(alignment: .leading, spacing: NorthSpacing.md) {
                Eyebrow(text: "The signal", color: AppColors.success)
                Text(signalCopy)
                    .font(.serif(19))
                    .foregroundStyle(AppColors.textPrimary)
                    .lineSpacing(3)

                NorthComparisonBar(
                    label: "Outdoor",
                    value: candidate.exposedOutcome.mean ?? 0,
                    maximum: maximumMean,
                    color: AppColors.success,
                    formattedValue: formatted(candidate.exposedOutcome.mean)
                )
                NorthComparisonBar(
                    label: "Indoor",
                    value: candidate.comparisonOutcome.mean ?? 0,
                    maximum: maximumMean,
                    color: AppColors.health,
                    formattedValue: formatted(candidate.comparisonOutcome.mean)
                )

                Text("\(candidate.supportingEvidenceLogIDs.count) supporting records")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(AppColors.textTertiary)
            }
            .padding(NorthSpacing.lg)
            .northCard(.evidence)

            NorthStateCard(
                eyebrow: "Counter-signal",
                title: "This pattern is not a guarantee.",
                detail: "\(candidate.counterEvidenceLogIDs.count) comparison records show that stress can still vary for other reasons.",
                symbol: "flag",
                role: .warning
            )

            privacyCard

            generationStatus

            if backendConfigured {
                PrimaryButton(
                    title: generationState == .generating ? "Generating Compass…" : "Generate my Compass",
                    systemImage: generationState == .generating ? "hourglass" : "sparkles",
                    isDisabled: !approved || generationState == .generating,
                    action: onGenerate
                )
            } else {
                PrimaryButton(
                    title: "Create private hypothesis",
                    systemImage: "lock.shield",
                    action: onCreateFallback
                )
            }
        }
    }

    private var insufficientEvidence: some View {
        let progress = NorthPresentation.evidenceProgress(
            total: totalDays,
            required: PatternEvidencePolicy.weekly.minimumTotalOutcomeDays
        )

        return VStack(alignment: .leading, spacing: NorthSpacing.md) {
            NorthPageHeader(
                eyebrow: "Compass Loop · Collecting",
                title: AttributedString("A pattern needs more evidence."),
                detail: "Log outdoor time and a same-day stress score. \(AppBrand.name) waits for enough comparison days before suggesting anything."
            )

            VStack(alignment: .leading, spacing: NorthSpacing.md) {
                HStack {
                    Eyebrow(text: "Evidence progress")
                    Spacer()
                    Text("\(totalDays) / \(PatternEvidencePolicy.weekly.minimumTotalOutcomeDays) days")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(AppColors.textPrimary)
                }
                ThinBar(value: progress.fraction, accent: AppColors.accent, height: 7)
                    .accessibilityLabel("Evidence progress")
                    .accessibilityValue(progress.accessibilityValue)

                requirementRow(
                    title: "Outdoor days",
                    value: candidate.exposedOutcome.sampleCount,
                    required: PatternEvidencePolicy.weekly.minimumOutcomeDaysPerGroup
                )
                requirementRow(
                    title: "Comparison days",
                    value: candidate.comparisonOutcome.sampleCount,
                    required: PatternEvidencePolicy.weekly.minimumOutcomeDaysPerGroup
                )
            }
            .padding(NorthSpacing.lg)
            .northCard(.elevated)

            NorthStateCard(
                eyebrow: "Private by design",
                title: "Nothing has left your phone.",
                detail: "Your journal text, name, and location are not needed to calculate this signal.",
                symbol: "lock.shield"
            )
        }
    }

    private var privacyCard: some View {
        VStack(alignment: .leading, spacing: NorthSpacing.sm) {
            if backendConfigured {
                Eyebrow(text: "What leaves your phone")
                disclosureRow(symbol: "checkmark", text: "Dated stress and outdoor measurements", color: AppColors.success)
                disclosureRow(symbol: "checkmark", text: "Request-scoped evidence labels — not database IDs", color: AppColors.success)
                disclosureRow(symbol: "shield", text: "A random installation token for abuse protection", color: AppColors.success)
                disclosureRow(symbol: "xmark", text: "No name, location, goals, notes, or provider key", color: AppColors.health)

                Divider().overlay(AppColors.divider)

                Toggle("Include my latest weekly reflection", isOn: $includeReflection)
                    .font(.system(size: 13, weight: .semibold))
                    .tint(AppColors.accent)
                    .disabled(!reflectionAvailable)
                if !reflectionAvailable {
                    Text("Save a weekly reflection first if you want to add narrative context.")
                        .font(.system(size: 10.5))
                        .foregroundStyle(AppColors.textTertiary)
                }

                Divider().overlay(AppColors.divider)

                Toggle("I approve sending this summary to the secure backend", isOn: $approved)
                    .font(.system(size: 13, weight: .semibold))
                    .tint(AppColors.accent)

                Text("The backend uses OpenAI to generate one bounded hypothesis. You can retry or stay entirely on-device.")
                    .font(.system(size: 10.5))
                    .foregroundStyle(AppColors.textTertiary)
                    .lineSpacing(2)

                Link("Read the privacy policy", destination: AppLinks.privacyPolicy)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(AppColors.accent)
                    .accessibilityHint("Opens in your browser")
            } else {
                Eyebrow(text: "Private fallback")
                disclosureRow(symbol: "lock", text: "Nothing leaves this phone", color: AppColors.success)
                disclosureRow(symbol: "checkmark", text: "Uses only the evidence shown above", color: AppColors.success)
                Text("Live generation is not configured in this build. The fallback is clearly labeled and can still become a seven-day experiment.")
                    .font(.system(size: 10.5))
                    .foregroundStyle(AppColors.textTertiary)
                    .lineSpacing(2)
            }
        }
        .padding(NorthSpacing.lg)
        .northCard(.standard)
    }

    @ViewBuilder
    private var generationStatus: some View {
        switch generationState {
        case .idle, .generated:
            EmptyView()

        case .generating:
            VStack(alignment: .leading, spacing: NorthSpacing.sm) {
                HStack(spacing: NorthSpacing.sm) {
                    ProgressView()
                        .tint(AppColors.accent)
                    Text("Generating one evidence-bound hypothesis…")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(AppColors.textPrimary)
                }
                Text("\(AppBrand.name) will reject any answer that invents evidence or changes the experiment boundary.")
                    .font(.system(size: 11))
                    .foregroundStyle(AppColors.textTertiary)
            }
            .padding(NorthSpacing.lg)
            .northCard(.elevated)
            .accessibilityElement(children: .combine)
            .accessibilityLabel("Generating Compass")

        case .insufficientData:
            NorthStateCard(
                eyebrow: "More evidence needed",
                title: "The service did not create a hypothesis.",
                detail: "Your local evidence is unchanged. Continue logging stress and outdoor time, then try again.",
                symbol: "chart.xyaxis.line",
                role: .warning
            )

        case .safetyRedirect:
            NorthStateCard(
                eyebrow: "A human response is better here",
                title: "Compass paused this reflection.",
                detail: "This content needs support beyond an automated wellness experiment. Consider reaching out to someone you trust or an appropriate local support service.",
                symbol: "person.2",
                role: .warning
            )

        case .failure(let failure):
            VStack(alignment: .leading, spacing: NorthSpacing.sm) {
                NorthStateCard(
                    eyebrow: "Live generation stopped",
                    title: failure.title,
                    detail: failure.detail,
                    symbol: "exclamationmark.triangle",
                    role: .warning
                )

                if failure.canRetry {
                    actionButton("Retry live generation", symbol: "arrow.clockwise", action: onRetry)
                }
                if failure != .consentRequired {
                    actionButton("Use private fallback", symbol: "lock.shield", action: onCreateFallback)
                }
            }
        }
    }

    private var headline: AttributedString {
        var value = AttributedString("A pattern worth testing.")
        if let range = value.range(of: "testing") {
            value[range].font = .serif(30).italic()
        }
        return value
    }

    private var signalCopy: String {
        "On \(candidate.exposedOutcome.sampleCount) outdoor days, stress averaged \(formatted(candidate.exposedOutcome.mean)) versus \(formatted(candidate.comparisonOutcome.mean)) on comparison days."
    }

    private func formatted(_ value: Double?) -> String {
        guard let value else { return "—" }
        return value.formatted(.number.precision(.fractionLength(1)))
    }

    private func disclosureRow(symbol: String, text: String, color: Color) -> some View {
        HStack(spacing: NorthSpacing.xs) {
            Image(systemName: symbol)
                .font(.system(size: 10, weight: .bold))
                .foregroundStyle(color)
                .frame(width: 14)
            Text(text)
                .font(.system(size: 12))
                .foregroundStyle(AppColors.textSecondaryStrong)
        }
    }

    private func actionButton(
        _ title: String,
        symbol: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: NorthSpacing.xs) {
                Image(systemName: symbol)
                Text(title)
                Spacer()
                Image(systemName: "arrow.right")
            }
            .font(.system(size: 12, weight: .semibold))
            .foregroundStyle(AppColors.textPrimary)
            .frame(minHeight: 44)
            .padding(.horizontal, NorthSpacing.sm)
            .northCard(.interactive, cornerRadius: NorthRadius.control)
        }
        .buttonStyle(.plain)
    }

    private func requirementRow(title: String, value: Int, required: Int) -> some View {
        HStack {
            Text(title)
                .font(.system(size: 12))
                .foregroundStyle(AppColors.textSecondaryStrong)
            Spacer()
            NorthStatusPill(
                title: "\(value) / \(required)",
                symbol: value >= required ? "checkmark" : "ellipsis",
                role: value >= required ? .success : .neutral
            )
        }
    }
}
