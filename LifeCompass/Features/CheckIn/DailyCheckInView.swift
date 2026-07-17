import SwiftData
import SwiftUI

struct DailyCheckInView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @Query(sort: \Goal.createdAt, order: .reverse) private var goals: [Goal]
    @Query(sort: \DailyAction.date, order: .reverse) private var actions: [DailyAction]

    @State private var category: GoalCategory
    @State private var logType: LogType
    @State private var value: Double
    @State private var note = ""
    @State private var selectedGoalId: UUID?
    @State private var savedPulse = false

    init(initialCategory: GoalCategory = .mind, initialLogType: LogType? = nil) {
        _category = State(initialValue: initialCategory)
        _logType = State(initialValue: initialLogType ?? LogType.available(for: initialCategory).first ?? .custom)
        _value = State(initialValue: (initialLogType ?? .mood) == .mood ? 7 : 1)
    }

    private var filteredGoals: [Goal] {
        goals.filter { $0.category == category && !$0.isCompleted }
    }

    private var todayActions: [DailyAction] {
        actions
            .filter { Calendar.current.isDateInToday($0.date) }
            .sorted { !$0.isCompleted && $1.isCompleted }
    }

    private var accent: Color { category.accentColor }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                appBar
                intro
                categoryPicker
                logTypePicker
                valueEntry
                noteCard
                linkedGoalPicker
                saveButton
                actionsList
            }
            .padding(.bottom, 24)
        }
        .scrollIndicators(.hidden)
        .navigationBarHidden(true)
        .screenBackground()
        .onChange(of: category) { _, newValue in
            let available = LogType.available(for: newValue)
            if !available.contains(logType) {
                logType = available.first ?? .custom
            }
            selectedGoalId = nil
        }
        .onChange(of: logType) { _, newValue in
            value = defaultValue(for: newValue)
            note = ""
        }
    }

    // MARK: - AppBar
    private var appBar: some View {
        HStack(alignment: .center, spacing: 12) {
            Button {
                Haptics.softTap()
                dismiss()
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 17))
                    .foregroundStyle(AppColors.ink)
                    .frame(width: 32, height: 32)
            }
            .buttonStyle(.plain)

            VStack(spacing: 2) {
                Eyebrow(text: "Daily Check-in")
                Text(logType.title)
                    .font(.serif(20))
                    .tracking(-0.1)
                    .foregroundStyle(AppColors.ink)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity)

            Button {
                dismiss()
            } label: {
                Text("Skip")
                    .font(.system(size: 13))
                    .foregroundStyle(AppColors.ink3)
                    .frame(width: 32, height: 32, alignment: .center)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 18)
        .padding(.top, 8)
    }

    // MARK: - Intro
    private var intro: some View {
        VStack(alignment: .leading, spacing: 8) {
            (Text("How is your ") + Text("inner weather").italic().foregroundColor(accent) + Text(" today?"))
                .font(.serif(26))
                .tracking(-0.2)
                .foregroundStyle(AppColors.ink)
                .lineSpacing(2)

            EditorialBody(
                text: "Small daily notes help us connect today with your bigger goals.",
                size: 13
            )
        }
        .padding(.horizontal, 22)
        .padding(.top, 4)
    }

    // MARK: - Category picker (3 columns)
    private var categoryPicker: some View {
        HStack(spacing: 4) {
            ForEach([GoalCategory.health, .money, .mind], id: \.self) { cat in
                let isActive = cat == category
                Button {
                    Haptics.softTap()
                    withAnimation(.easeInOut(duration: 0.18)) {
                        category = cat
                    }
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: cat.symbol)
                            .font(.system(size: 12, weight: .regular))
                        Text(cat.title)
                            .font(.system(size: 12.5, weight: .semibold))
                    }
                    .foregroundStyle(isActive ? cat.accentColor : AppColors.ink3)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .background(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .fill(isActive ? AppColors.paperHi : Color.clear)
                            .shadow(color: AppColors.ink.opacity(isActive ? 0.06 : 0), radius: 2, y: 1)
                    )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(4)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(AppColors.ink.opacity(0.05))
        )
        .padding(.horizontal, 18)
    }

    // MARK: - Log type chip picker
    private var logTypePicker: some View {
        VStack(alignment: .leading, spacing: 8) {
            Eyebrow(text: "Check-in type")
                .padding(.leading, 4)

            // Use FlexibleHStack-like behavior with a grid
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 90), spacing: 6)], alignment: .leading, spacing: 6) {
                ForEach(LogType.available(for: category)) { type in
                    let isActive = type == logType
                    Button {
                        Haptics.softTap()
                        logType = type
                    } label: {
                        Text(type.title)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(isActive ? AppColors.paperHi : AppColors.ink2)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 7)
                            .background(
                                Capsule()
                                    .fill(isActive ? AppColors.ink : AppColors.paper)
                            )
                            .overlay(
                                Capsule()
                                    .strokeBorder(AppColors.line, lineWidth: isActive ? 0 : 1)
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(.horizontal, 18)
    }

    // MARK: - Value entry
    @ViewBuilder
    private var valueEntry: some View {
        VStack(alignment: .leading, spacing: 14) {
            if logType == .mood || logType == .stress {
                moodCard
            } else if logType == .gratitude {
                Text("")  // gratitude goes in note card
            } else if isCompletionType(logType) {
                HStack(spacing: 10) {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(accent)
                    Text("This will be logged as completed for today.")
                        .font(.system(size: 13))
                        .foregroundStyle(AppColors.ink2)
                    Spacer()
                }
                .padding(16)
                .premiumCard(elevated: true)
            } else {
                VStack(alignment: .leading, spacing: 8) {
                    Eyebrow(text: "Value")
                        .padding(.leading, 4)
                    HStack {
                        TextField("Value", value: $value, format: .number)
                            .keyboardType(.decimalPad)
                            .font(.serif(28))
                            .foregroundStyle(AppColors.ink)
                        Spacer()
                    }
                    .padding(16)
                    .premiumCard(elevated: true)
                }
            }
        }
        .padding(.horizontal, 18)
    }

    private var moodCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .bottom) {
                VStack(alignment: .leading, spacing: 6) {
                    Eyebrow(text: logType == .mood ? "Today's mood" : "Today's stress")
                    HStack(alignment: .lastTextBaseline, spacing: 6) {
                        Text("\(Int(value))")
                            .font(.serif(64))
                            .tracking(-1)
                            .foregroundStyle(AppColors.ink)
                        Text("/ 10")
                            .font(.system(size: 13))
                            .foregroundStyle(AppColors.ink3)
                    }
                    Text(moodWord(value))
                        .font(.serif(16))
                        .italic()
                        .foregroundStyle(accent)
                }

                Spacer()

                Circle()
                    .fill(category.softColor)
                    .frame(width: 70, height: 70)
                    .overlay(
                        Image(systemName: moodIcon(value))
                            .font(.system(size: 36, weight: .regular))
                            .foregroundStyle(accent)
                    )
            }

            Slider(value: $value, in: 1...10, step: 1)
                .tint(accent)

            HStack {
                Text("Low").font(.system(size: 11)).foregroundStyle(AppColors.ink3)
                Spacer()
                Text("Calm").font(.system(size: 11)).foregroundStyle(AppColors.ink3)
                Spacer()
                Text("Bright").font(.system(size: 11)).foregroundStyle(AppColors.ink3)
            }
        }
        .padding(22)
        .premiumCard(elevated: true)
    }

    private func moodWord(_ value: Double) -> String {
        switch Int(value) {
        case 1...3: return "Gentle and tender"
        case 4...5: return "Steady and quiet"
        case 6...7: return "Quietly steady"
        case 8...9: return "Bright and clear"
        default: return "Radiantly alive"
        }
    }

    private func moodIcon(_ value: Double) -> String {
        switch Int(value) {
        case 1...3: return "face.dashed"
        case 4...6: return "face.smiling.inverse"
        default: return "face.smiling"
        }
    }

    // MARK: - Note card
    private var noteCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Eyebrow(text: logType == .gratitude ? "What are you grateful for?" : "Add a note (optional)")
                .padding(.leading, 4)

            TextField(
                logType == .gratitude ? "Write your gratitude here…" : "Started the day with a walk by the river. Felt clearer afterwards.",
                text: $note,
                axis: .vertical
            )
            .font(.serif(15))
            .italic(!note.isEmpty ? false : true)
            .foregroundStyle(note.isEmpty ? AppColors.ink3 : AppColors.ink2)
            .lineLimit(3...8)
            .padding(16)
            .premiumCard()
        }
        .padding(.horizontal, 18)
    }

    // MARK: - Linked goal
    private var linkedGoalPicker: some View {
        VStack(alignment: .leading, spacing: 8) {
            Eyebrow(text: "Linked goal")
                .padding(.leading, 4)

            Menu {
                Button("No specific goal") { selectedGoalId = nil }
                ForEach(filteredGoals) { goal in
                    Button(goal.title) { selectedGoalId = goal.id }
                }
            } label: {
                HStack(spacing: 12) {
                    CategoryIconBadge(category: category, size: 32, cornerRadius: 10, iconSize: 14)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(selectedGoal?.title ?? "No specific goal")
                            .font(.system(size: 13.5, weight: .semibold))
                            .foregroundStyle(AppColors.ink)
                            .lineLimit(1)
                        Text(selectedGoalSubtitle)
                            .font(.system(size: 11))
                            .foregroundStyle(AppColors.ink3)
                    }
                    Spacer()
                    Image(systemName: "chevron.down")
                        .font(.system(size: 11))
                        .foregroundStyle(AppColors.ink3)
                }
                .padding(14)
                .background(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(AppColors.paper)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .strokeBorder(AppColors.lineSoft, lineWidth: 1)
                )
            }
            .menuStyle(.button)
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 18)
    }

    private var selectedGoal: Goal? {
        goals.first { $0.id == selectedGoalId }
    }

    private var selectedGoalSubtitle: String {
        guard let goal = selectedGoal else { return "Optional · tap to link to a goal" }
        return "\(goal.category.title) · \(goal.resolvedLevel.title)"
    }

    // MARK: - Save
    private var saveButton: some View {
        PrimaryButton(title: savedPulse ? "Saved" : "Save check-in", systemImage: "checkmark") {
            saveLog()
        }
        .disabled(isSaveDisabled)
        .padding(.horizontal, 18)
        .padding(.top, 4)
    }

    private var isSaveDisabled: Bool {
        logType == .gratitude && note.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    // MARK: - Today's actions
    private var actionsList: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Today's actions")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(AppColors.ink)
                .padding(.leading, 4)

            if todayActions.isEmpty {
                Text("No actions for today yet.")
                    .font(.system(size: 13))
                    .foregroundStyle(AppColors.ink3)
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .premiumCard()
            } else {
                VStack(spacing: 0) {
                    ForEach(Array(todayActions.prefix(6).enumerated()), id: \.element.id) { index, action in
                        Button {
                            toggle(action)
                        } label: {
                            HStack(spacing: 12) {
                                ZStack {
                                    Circle()
                                        .stroke(action.isCompleted ? Color.clear : action.category.accentColor, lineWidth: 1.5)
                                    Circle()
                                        .fill(action.isCompleted ? action.category.accentColor : .clear)
                                    if action.isCompleted {
                                        Image(systemName: "checkmark")
                                            .font(.system(size: 10, weight: .bold))
                                            .foregroundStyle(.white)
                                    }
                                }
                                .frame(width: 20, height: 20)

                                Text(action.title)
                                    .font(.system(size: 13.5, weight: .medium))
                                    .foregroundStyle(action.isCompleted ? AppColors.ink3 : AppColors.ink)
                                    .strikethrough(action.isCompleted, color: AppColors.ink.opacity(0.25))
                                    .frame(maxWidth: .infinity, alignment: .leading)

                                Eyebrow(text: action.category.title, color: action.category.accentColor)
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 12)
                            .overlay(alignment: .bottom) {
                                if index < min(5, todayActions.count - 1) {
                                    Rectangle()
                                        .fill(AppColors.lineSoft)
                                        .frame(height: 1)
                                        .padding(.horizontal, 16)
                                }
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
                .premiumCard()
            }
        }
        .padding(.horizontal, 18)
    }

    // MARK: - Actions
    private func saveLog() {
        let selectedGoal = goals.first { $0.id == selectedGoalId }

        _ = try? CheckInService.saveLog(
            category: category,
            logType: logType,
            value: value,
            note: note,
            linkedGoal: selectedGoal,
            in: modelContext
        )
        Haptics.success()

        withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
            savedPulse = true
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
            savedPulse = false
            dismiss()
        }

        note = ""
    }

    private func toggle(_ action: DailyAction) {
        action.isCompleted.toggle()
        if action.isCompleted {
            Haptics.success()
        } else {
            Haptics.softTap()
        }
        try? modelContext.save()
    }

    private func isCompletionType(_ type: LogType) -> Bool {
        CheckInService.isCompletionType(type)
    }

    private func defaultValue(for type: LogType) -> Double {
        switch type {
        case .mood: 7
        case .stress: 5
        default: 1
        }
    }
}
