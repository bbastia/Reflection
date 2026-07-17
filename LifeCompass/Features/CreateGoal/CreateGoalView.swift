import SwiftData
import SwiftUI

struct CreateGoalView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @AppStorage("currencyPreference") private var currencyPreference = "₹"
    @AppStorage("weightUnitPreference") private var weightUnitPreference = "kg"

    @Query(sort: \Goal.createdAt, order: .reverse) private var goals: [Goal]

    private let goal: Goal?
    private let parentGoal: Goal?

    @State private var title: String
    @State private var category: GoalCategory
    @State private var goalType: GoalType
    @State private var level: GoalLevel
    @State private var parentGoalId: UUID?
    @State private var currentValue: Double
    @State private var targetValue: Double
    @State private var startValue: Double
    @State private var unit: String
    @State private var deadline: Date
    @State private var notes: String
    @State private var identityStatement: String
    @State private var habitStackTrigger: String
    @State private var selectedSuggestions: Set<String>

    init(goal: Goal? = nil, parentGoal: Goal? = nil) {
        self.goal = goal
        self.parentGoal = parentGoal
        _title = State(initialValue: goal?.title ?? "")
        _category = State(initialValue: goal?.category ?? parentGoal?.category ?? .health)
        _goalType = State(initialValue: goal?.goalType ?? .numeric)
        _level = State(initialValue: goal?.resolvedLevel ?? parentGoal?.resolvedLevel.nextChildLevel ?? .monthly)
        _parentGoalId = State(initialValue: goal?.parentGoalId ?? parentGoal?.id)
        _currentValue = State(initialValue: goal?.currentValue ?? 0)
        _targetValue = State(initialValue: goal?.targetValue ?? 1)
        _startValue = State(initialValue: goal?.startValue ?? 0)
        _unit = State(initialValue: goal?.unit ?? "kg")
        _deadline = State(initialValue: goal?.deadline ?? Calendar.current.date(byAdding: .month, value: 1, to: .now) ?? .now)
        _notes = State(initialValue: goal?.notes ?? "")
        _identityStatement = State(initialValue: goal?.identityStatement ?? "")
        _habitStackTrigger = State(initialValue: goal?.habitStackTrigger ?? "")
        _selectedSuggestions = State(initialValue: [])
    }

    private var accent: Color { category.accentColor }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                appBar
                intro
                titleField
                categoryChips
                levelAndParent
                targetsCard
                atomicHabitsCard
                suggestionsCard
                saveButton
            }
            .padding(.bottom, 30)
        }
        .scrollIndicators(.hidden)
        .navigationBarHidden(true)
        .screenBackground()
        .onAppear(perform: applyPreferredUnitIfNeeded)
        .onChange(of: category) { _, _ in applyPreferredUnitIfNeeded() }
        .onChange(of: goalType) { _, _ in applyPreferredUnitIfNeeded() }
        .onChange(of: level) { _, _ in resetParentIfNeeded() }
    }

    // MARK: - AppBar
    private var appBar: some View {
        HStack(alignment: .center) {
            Button("Cancel") { dismiss() }
                .font(.system(size: 13))
                .foregroundStyle(AppColors.ink3)
                .buttonStyle(.plain)

            Spacer()

            VStack(spacing: 2) {
                Eyebrow(text: goal == nil ? "New goal" : "Edit goal")
                Text(goal == nil ? "Define this goal" : title)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(AppColors.ink)
                    .lineLimit(1)
            }

            Spacer()

            Button {
                save()
            } label: {
                Text("Save")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(isSaveDisabled ? AppColors.ink3 : accent)
            }
            .buttonStyle(.plain)
            .disabled(isSaveDisabled)
        }
        .padding(.horizontal, 18)
        .padding(.top, 8)
    }

    // MARK: - Intro
    private var intro: some View {
        VStack(alignment: .leading, spacing: 6) {
            (Text("Define the ") + Text("shape").italic().foregroundColor(accent) + Text(" of this goal."))
                .font(.serif(26))
                .tracking(-0.2)
                .foregroundStyle(AppColors.ink)
                .lineSpacing(2)

            EditorialBody(
                text: "Add a clear title, pick where it fits, and we'll roll daily progress upward.",
                size: 13
            )
        }
        .padding(.horizontal, 22)
        .padding(.top, 4)
    }

    // MARK: - Title field
    private var titleField: some View {
        VStack(alignment: .leading, spacing: 8) {
            Eyebrow(text: "Goal title")
                .padding(.leading, 4)

            TextField("Reach a calm, sustainable weight", text: $title, axis: .vertical)
                .font(.serif(20))
                .tracking(-0.1)
                .foregroundStyle(AppColors.ink)
                .lineLimit(2)
                .padding(16)
                .premiumCard(elevated: true)
        }
        .padding(.horizontal, 18)
    }

    // MARK: - Category chips
    private var categoryChips: some View {
        VStack(alignment: .leading, spacing: 8) {
            Eyebrow(text: "Category")
                .padding(.leading, 4)

            FlowLayout(spacing: 8) {
                ForEach(GoalCategory.allCases) { cat in
                    let isActive = cat == category
                    Button {
                        Haptics.softTap()
                        category = cat
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: cat.symbol)
                                .font(.system(size: 12))
                            Text(cat.title)
                                .font(.system(size: 12, weight: .semibold))
                        }
                        .foregroundStyle(isActive ? cat.accentColor : AppColors.ink2)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(
                            Capsule()
                                .fill(isActive ? cat.softColor : AppColors.paper)
                        )
                        .overlay(
                            Capsule()
                                .strokeBorder(isActive ? cat.accentColor.opacity(0.2) : AppColors.line, lineWidth: 1)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(.horizontal, 18)
    }

    // MARK: - Level + parent
    private var levelAndParent: some View {
        HStack(spacing: 10) {
            menuCell(
                eyebrow: "Level",
                value: level.title
            ) {
                ForEach(GoalLevel.allCases) { lvl in
                    Button(lvl.title) { level = lvl }
                }
            }

            menuCell(
                eyebrow: "Parent goal",
                value: selectedParent?.title ?? "None",
                isPlaceholder: selectedParent == nil
            ) {
                Button("No parent") { parentGoalId = nil }
                ForEach(eligibleParentGoals) { parent in
                    Button("\(parent.resolvedLevel.title) · \(parent.title)") {
                        parentGoalId = parent.id
                    }
                }
            }
        }
        .padding(.horizontal, 18)
    }

    @ViewBuilder
    private func menuCell<Content: View>(eyebrow: String, value: String, isPlaceholder: Bool = false, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Eyebrow(text: eyebrow)
                .padding(.leading, 4)

            Menu {
                content()
            } label: {
                HStack {
                    Text(value)
                        .font(.system(size: 13.5, weight: .semibold))
                        .foregroundStyle(isPlaceholder ? AppColors.ink3 : AppColors.ink)
                        .lineLimit(1)
                    Spacer()
                    Image(systemName: "chevron.down")
                        .font(.system(size: 10))
                        .foregroundStyle(AppColors.ink3)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(AppColors.paper)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .strokeBorder(AppColors.lineSoft, lineWidth: 1)
                )
            }
            .menuStyle(.button)
            .buttonStyle(.plain)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - Targets card
    private var targetsCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Eyebrow(text: "Targets")
                .padding(.leading, 4)

            VStack(spacing: 14) {
                HStack(spacing: 12) {
                    targetField(label: "Start", value: $startValue, accent: false)
                    targetField(label: "Current", value: $currentValue, accent: false)
                    targetField(label: "Target", value: $targetValue, accent: true)
                }

                Divider().background(AppColors.lineSoft)

                HStack {
                    HStack(spacing: 8) {
                        Image(systemName: "calendar")
                            .font(.system(size: 13))
                            .foregroundStyle(AppColors.ink2)
                        Text("Deadline")
                            .font(.system(size: 13))
                            .foregroundStyle(AppColors.ink2)
                    }
                    Spacer()
                    DatePicker("", selection: $deadline, displayedComponents: .date)
                        .labelsHidden()
                        .tint(accent)
                }

                HStack {
                    Eyebrow(text: "Unit")
                    Spacer()
                    Menu {
                        ForEach(availableUnits, id: \.self) { u in
                            Button(u) { unit = u }
                        }
                    } label: {
                        HStack(spacing: 4) {
                            Text(unit.isEmpty ? "—" : unit)
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(AppColors.ink)
                            Image(systemName: "chevron.down")
                                .font(.system(size: 10))
                                .foregroundStyle(AppColors.ink3)
                        }
                    }
                }
            }
            .padding(16)
            .premiumCard()
        }
        .padding(.horizontal, 18)
    }

    private func targetField(label: String, value: Binding<Double>, accent: Bool) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Eyebrow(text: label)
            TextField("0", value: value, format: .number)
                .keyboardType(.decimalPad)
                .font(.serif(24))
                .tracking(-0.2)
                .foregroundStyle(accent ? self.accent : AppColors.ink)
            Text(unit)
                .font(.system(size: 10.5))
                .foregroundStyle(AppColors.ink3)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - Atomic Habits
    private var atomicHabitsCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Eyebrow(text: "Atomic Habits (Optional)")
                .padding(.leading, 4)

            VStack(spacing: 14) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Identity statement")
                        .font(.system(size: 13.5, weight: .semibold))
                        .foregroundStyle(AppColors.ink)
                    TextField("e.g. I am the type of person who reads every day", text: $identityStatement)
                        .font(.system(size: 14))
                        .foregroundStyle(AppColors.ink)
                        .padding(12)
                        .background(RoundedRectangle(cornerRadius: 10, style: .continuous).fill(AppColors.ink.opacity(0.04)))
                }

                VStack(alignment: .leading, spacing: 6) {
                    Text("Habit stack trigger")
                        .font(.system(size: 13.5, weight: .semibold))
                        .foregroundStyle(AppColors.ink)
                    TextField("e.g. After I pour my morning coffee...", text: $habitStackTrigger)
                        .font(.system(size: 14))
                        .foregroundStyle(AppColors.ink)
                        .padding(12)
                        .background(RoundedRectangle(cornerRadius: 10, style: .continuous).fill(AppColors.ink.opacity(0.04)))
                }
            }
            .padding(16)
            .premiumCard()
        }
        .padding(.horizontal, 18)
    }

    // MARK: - Suggestions
    private var suggestionsCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Eyebrow(text: "Daily action suggestions")
                .padding(.leading, 4)

            VStack(spacing: 0) {
                ForEach(Array(suggestions.enumerated()), id: \.element) { index, suggestion in
                    let isOn = selectedSuggestions.contains(suggestion)
                    Button {
                        toggleSuggestion(suggestion)
                    } label: {
                        VStack(spacing: 0) {
                            HStack(spacing: 12) {
                                ZStack {
                                    Circle()
                                        .stroke(isOn ? Color.clear : AppColors.line, lineWidth: 1.5)
                                    Circle()
                                        .fill(isOn ? accent : .clear)
                                    if isOn {
                                        Image(systemName: "checkmark")
                                            .font(.system(size: 11, weight: .bold))
                                            .foregroundStyle(.white)
                                    }
                                }
                                .frame(width: 20, height: 20)

                                Text(suggestion)
                                    .font(.system(size: 13.5, weight: .medium))
                                    .foregroundStyle(AppColors.ink)
                                    .frame(maxWidth: .infinity, alignment: .leading)

                                Eyebrow(text: "Daily", color: AppColors.ink3)
                            }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 12)

                            if index < suggestions.count - 1 {
                                Rectangle()
                                    .fill(AppColors.lineSoft)
                                    .frame(height: 1)
                                    .padding(.horizontal, 14)
                            }
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.vertical, 6)
            .premiumCard()
        }
        .padding(.horizontal, 18)
    }

    private var saveButton: some View {
        PrimaryButton(title: goal == nil ? "Save goal" : "Update goal", systemImage: "checkmark") {
            save()
        }
        .disabled(isSaveDisabled)
        .padding(.horizontal, 18)
        .padding(.top, 8)
    }

    // MARK: - Computed
    private var availableUnits: [String] {
        ["kg", "lb", "₹", "$", "€", "days", "score", "books", "custom"]
    }

    private var suggestions: [String] {
        switch category {
        case .health:
            ["Workout", "Walk 8,000 steps", "Eat within calorie target", "Sleep 7+ hours", "Log weight"]
        case .money:
            ["Save money", "Avoid unnecessary spending", "Track expense", "Invest", "Pay debt"]
        case .mind:
            ["Mood check-in", "Gratitude note", "Meditation", "Outdoor walk", "Social connection"]
        case .growth:
            ["Read", "Study for 20 minutes", "Practice one skill"]
        case .relationships:
            ["Message someone", "Call family", "Plan quality time"]
        }
    }

    private var eligibleParentGoals: [Goal] {
        ProgressEngine.eligibleParents(for: goal, level: level, in: goals)
    }

    private var selectedParent: Goal? {
        guard let parentGoalId else { return nil }
        return goals.first { $0.id == parentGoalId } ?? (parentGoal?.id == parentGoalId ? parentGoal : nil)
    }

    private var isSaveDisabled: Bool {
        title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || deadline <= Calendar.current.startOfDay(for: .now)
    }

    private func toggleSuggestion(_ suggestion: String) {
        if selectedSuggestions.contains(suggestion) {
            selectedSuggestions.remove(suggestion)
        } else {
            selectedSuggestions.insert(suggestion)
        }
        Haptics.softTap()
    }

    private func applyPreferredUnitIfNeeded() {
        guard goal == nil else { return }
        switch goalType {
        case .weight: unit = weightUnitPreference
        case .money: unit = currencyPreference
        case .mood: unit = "score"
        case .consistency: unit = "days"
        default: break
        }
    }

    private func resetParentIfNeeded() {
        guard let parentGoalId else { return }
        let parentIsEligible = eligibleParentGoals.contains { $0.id == parentGoalId }
        if !parentIsEligible {
            self.parentGoalId = nil
        }
    }

    private func save() {
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)

        if let goal {
            goal.title = trimmedTitle
            goal.category = category
            goal.goalType = goalType
            goal.resolvedLevel = level
            goal.parentGoalId = parentGoalId
            goal.currentValue = currentValue
            goal.targetValue = targetValue
            goal.startValue = startValue
            goal.unit = unit
            goal.deadline = deadline
            goal.notes = notes
            goal.identityStatement = identityStatement.isEmpty ? nil : identityStatement
            goal.habitStackTrigger = habitStackTrigger.isEmpty ? nil : habitStackTrigger
            goal.updatedAt = .now
        } else {
            let newGoal = Goal(
                title: trimmedTitle,
                category: category,
                goalType: goalType,
                currentValue: currentValue,
                targetValue: targetValue,
                startValue: startValue,
                unit: unit == "custom" ? "" : unit,
                parentGoalId: parentGoalId,
                level: level,
                deadline: deadline,
                notes: notes,
                identityStatement: identityStatement.isEmpty ? nil : identityStatement,
                habitStackTrigger: habitStackTrigger.isEmpty ? nil : habitStackTrigger
            )
            modelContext.insert(newGoal)
            for suggestion in selectedSuggestions {
                modelContext.insert(DailyAction(title: suggestion, category: category, linkedGoalId: newGoal.id))
            }
        }

        try? modelContext.save()
        Haptics.success()
        dismiss()
    }
}

// Simple flow layout for category chips that wrap to next row.
struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let maxWidth = proposal.width ?? .infinity
        var totalHeight: CGFloat = 0
        var rowWidth: CGFloat = 0
        var rowHeight: CGFloat = 0
        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if rowWidth + size.width + spacing > maxWidth {
                totalHeight += rowHeight + spacing
                rowWidth = size.width + spacing
                rowHeight = size.height
            } else {
                rowWidth += size.width + spacing
                rowHeight = max(rowHeight, size.height)
            }
        }
        totalHeight += rowHeight
        return CGSize(width: maxWidth, height: totalHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = bounds.minX
        var y = bounds.minY
        var rowHeight: CGFloat = 0
        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x + size.width > bounds.maxX {
                x = bounds.minX
                y += rowHeight + spacing
                rowHeight = 0
            }
            subview.place(at: CGPoint(x: x, y: y), proposal: .init(size))
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
    }
}
