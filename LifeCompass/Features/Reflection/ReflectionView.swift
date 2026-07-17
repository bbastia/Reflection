import SwiftData
import SwiftUI

struct ReflectionView: View {
    @Environment(\.modelContext) private var modelContext

    @Query(sort: \Reflection.weekStartDate, order: .reverse) private var reflections: [Reflection]
    @Query(sort: \Goal.createdAt, order: .reverse) private var goals: [Goal]
    @Query(sort: \DailyLog.date, order: .reverse) private var logs: [DailyLog]

    @State private var wentWell = ""
    @State private var blockers = ""
    @State private var nextFocus = ""
    @State private var loadedReflectionId: UUID?
    @State private var saved = false

    private var weekStartDate: Date {
        Calendar.current.dateInterval(of: .weekOfYear, for: .now)?.start ?? Calendar.current.startOfDay(for: .now)
    }

    private var existingReflection: Reflection? {
        reflections.first { Calendar.current.isDate($0.weekStartDate, inSameDayAs: weekStartDate) }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                appBar
                header
                summaryPills
                promptCard(eyebrow: "01 · Wins", title: "What went well this week?", placeholder: "I walked four mornings in a row, and I noticed I was more patient.", text: $wentWell)
                promptCard(eyebrow: "02 · Friction", title: "What blocked you?", placeholder: "Late-night scrolling pushed sleep later.", text: $blockers)
                promptCard(eyebrow: "03 · Next focus", title: "One focus for next week?", placeholder: "A single practical theme — small enough to feel achievable.", text: $nextFocus)
                PrimaryButton(title: saved ? "Reflection saved" : "Save reflection", systemImage: "checkmark") {
                    saveReflection()
                }
                .padding(.horizontal, 18)
                .padding(.top, 4)
                .padding(.bottom, 120)
            }
        }
        .scrollIndicators(.hidden)
        .navigationBarHidden(true)
        .screenBackground()
        .onAppear(perform: loadExistingReflection)
        .onChange(of: existingReflection?.id) { _, _ in
            loadExistingReflection()
        }
    }

    // MARK: - AppBar
    private var appBar: some View {
        HStack(alignment: .center, spacing: 12) {
            Spacer().frame(width: 32)

            VStack(spacing: 2) {
                Eyebrow(text: "Weekly Reflection")
                Text("Week \(Calendar.current.component(.weekOfYear, from: .now))")
                    .font(.serif(20))
                    .tracking(-0.1)
                    .foregroundStyle(AppColors.ink)
            }
            .frame(maxWidth: .infinity)

            Button {} label: {
                Text("Past")
                    .font(.system(size: 13))
                    .foregroundStyle(AppColors.ink3)
                    .frame(width: 32, height: 32, alignment: .trailing)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 18)
        .padding(.top, 8)
    }

    // MARK: - Header
    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            Eyebrow(text: weekRangeLabel)
            (Text("A gentle weekly ") + Text("reset").italic() + Text("."))
                .font(.serif(28))
                .tracking(-0.25)
                .foregroundStyle(AppColors.ink)
                .lineSpacing(2)
            EditorialBody(
                text: "Reflect on what helped, what got in the way, and one focus that would make next week easier.",
                size: 13
            )
        }
        .padding(.horizontal, 22)
        .padding(.top, 4)
    }

    private var weekRangeLabel: String {
        let calendar = Calendar.current
        guard let interval = calendar.dateInterval(of: .weekOfYear, for: .now) else { return "" }
        let start = interval.start
        let end = calendar.date(byAdding: .day, value: -1, to: interval.end) ?? interval.end
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d"
        return "\(formatter.string(from: start)) — \(formatter.string(from: end))"
    }

    // MARK: - Summary pills
    private var summaryPills: some View {
        let best = bestCategory
        let worst = needsAttention
        let bestProgress = ProgressEngine.categoryProgress(category: best, goals: goals, logs: logs)
        let worstProgress = ProgressEngine.categoryProgress(category: worst, goals: goals, logs: logs)

        return HStack(spacing: 10) {
            summaryPill(label: "Best week", value: bestProgress, category: best)
            summaryPill(label: "Needs attention", value: worstProgress, category: worst)
        }
        .padding(.horizontal, 18)
    }

    private func summaryPill(label: String, value: Double, category: GoalCategory) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                CategoryDot(category: category)
                Eyebrow(text: label, color: category.accentColor)
            }
            Text(category.title)
                .font(.serif(22))
                .tracking(-0.1)
                .foregroundStyle(AppColors.ink)
            Text("\(Int(value * 100))% of weekly average")
                .font(.system(size: 12))
                .foregroundStyle(AppColors.ink3)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .northCard(.standard)
        .accessibilityElement(children: .combine)
    }

    // MARK: - Prompt card
    private func promptCard(eyebrow: String, title: String, placeholder: String, text: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Eyebrow(text: eyebrow)
            Text(title)
                .font(.serif(19))
                .tracking(-0.1)
                .foregroundStyle(AppColors.ink)
                .fixedSize(horizontal: false, vertical: true)

            ZStack(alignment: .topLeading) {
                if text.wrappedValue.isEmpty {
                    Text(placeholder)
                        .font(.serif(15))
                        .italic()
                        .foregroundStyle(AppColors.ink3)
                        .padding(12)
                }
                TextField("", text: text, axis: .vertical)
                    .font(.serif(15))
                    .foregroundStyle(AppColors.ink)
                    .lineLimit(4...10)
                    .padding(12)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(AppColors.ink.opacity(0.03))
            )
        }
        .padding(18)
        .premiumCard(elevated: true)
        .padding(.horizontal, 18)
    }

    // MARK: - Helpers
    private var bestCategory: GoalCategory {
        [.health, .money, .mind]
            .max { first, second in
                ProgressEngine.categoryProgress(category: first, goals: goals, logs: logs) <
                ProgressEngine.categoryProgress(category: second, goals: goals, logs: logs)
            } ?? .health
    }

    private var needsAttention: GoalCategory {
        [.health, .money, .mind]
            .min { first, second in
                ProgressEngine.categoryProgress(category: first, goals: goals, logs: logs) <
                ProgressEngine.categoryProgress(category: second, goals: goals, logs: logs)
            } ?? .mind
    }

    private func loadExistingReflection() {
        guard loadedReflectionId != existingReflection?.id else { return }
        wentWell = existingReflection?.wentWell ?? ""
        blockers = existingReflection?.blockers ?? ""
        nextFocus = existingReflection?.nextFocus ?? ""
        loadedReflectionId = existingReflection?.id
    }

    private func saveReflection() {
        if let existingReflection {
            existingReflection.wentWell = wentWell
            existingReflection.blockers = blockers
            existingReflection.nextFocus = nextFocus
        } else {
            modelContext.insert(
                Reflection(
                    weekStartDate: weekStartDate,
                    wentWell: wentWell,
                    blockers: blockers,
                    nextFocus: nextFocus
                )
            )
        }
        try? modelContext.save()
        Haptics.success()

        withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
            saved = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) { saved = false }
    }
}
