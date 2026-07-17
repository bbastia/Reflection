import SwiftData
import SwiftUI
import UserNotifications

struct CreateEditHabitView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    @Query(sort: \Goal.createdAt, order: .reverse) private var goals: [Goal]
    @Query(sort: \Habit.scheduledTimeMinutes) private var allHabits: [Habit]

    private let habit: Habit?
    private let weekdaySymbols = ["S", "M", "T", "W", "T", "F", "S"]
    private let presetTags = ["Morning", "Evening", "Workday"]

    @State private var title: String
    @State private var category: GoalCategory
    @State private var routineTag: String
    @State private var time: Date
    @State private var weekdayMask: Int
    @State private var linkedGoalId: UUID?
    @State private var notificationsEnabled: Bool
    @State private var permissionDeniedNotice: Bool = false

    init(habit: Habit? = nil) {
        self.habit = habit

        _title = State(initialValue: habit?.title ?? "")
        _category = State(initialValue: habit?.category ?? .mind)
        _routineTag = State(initialValue: habit?.routineTag ?? "")
        let initialMinutes = habit?.scheduledTimeMinutes ?? 7 * 60
        _time = State(initialValue: Habit.date(fromMinutes: initialMinutes))
        _weekdayMask = State(initialValue: habit?.weekdayMask ?? Habit.allDaysMask)
        _linkedGoalId = State(initialValue: habit?.linkedGoalId)
        _notificationsEnabled = State(initialValue: habit?.notificationsEnabled ?? true)
    }

    private var accent: Color { category.accentColor }

    private var isSaveDisabled: Bool {
        title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || weekdayMask == 0
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                appBar
                intro
                titleField
                categoryChips
                routineTagSection
                timeAndDaysCard
                linkedGoalCard
                reminderToggleCard
                if permissionDeniedNotice {
                    deniedBanner
                }
                saveButton
            }
            .padding(.bottom, 30)
        }
        .scrollIndicators(.hidden)
        .navigationBarHidden(true)
        .screenBackground()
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
                Eyebrow(text: habit == nil ? "New habit" : "Edit habit")
                Text(habit == nil ? "Add a habit" : title)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(AppColors.ink)
                    .lineLimit(1)
            }

            Spacer()

            Button {
                Task { await save() }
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
            (Text("A small habit, ") + Text("shaped").italic().foregroundColor(accent) + Text(" by time."))
                .font(.serif(24))
                .tracking(-0.2)
                .foregroundStyle(AppColors.ink)
                .lineSpacing(2)

            EditorialBody(
                text: "Pick the time, the days, and let us nudge you. Link to a goal if you'd like the action to count toward it.",
                size: 13
            )
        }
        .padding(.horizontal, 22)
        .padding(.top, 4)
    }

    // MARK: - Title
    private var titleField: some View {
        VStack(alignment: .leading, spacing: 8) {
            Eyebrow(text: "Habit")
                .padding(.leading, 4)
            TextField("Meditate for ten minutes", text: $title, axis: .vertical)
                .font(.serif(20))
                .tracking(-0.1)
                .foregroundStyle(AppColors.ink)
                .lineLimit(2)
                .padding(16)
                .premiumCard(elevated: true)
        }
        .padding(.horizontal, 18)
    }

    // MARK: - Category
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

    // MARK: - Routine tag
    private var routineTagSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Eyebrow(text: "Routine (optional)")
                .padding(.leading, 4)

            VStack(alignment: .leading, spacing: 12) {
                TextField("Morning, Evening, Workday…", text: $routineTag)
                    .font(.system(size: 14.5))
                    .foregroundStyle(AppColors.ink)
                    .padding(12)
                    .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(AppColors.ink.opacity(0.04)))

                if !suggestedTags.isEmpty {
                    FlowLayout(spacing: 6) {
                        ForEach(suggestedTags, id: \.self) { suggestion in
                            Button {
                                Haptics.softTap()
                                routineTag = suggestion
                            } label: {
                                Text(suggestion)
                                    .font(.system(size: 11.5, weight: .semibold))
                                    .foregroundStyle(AppColors.ink2)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 5)
                                    .background(Capsule().fill(AppColors.paper))
                                    .overlay(Capsule().strokeBorder(AppColors.lineSoft, lineWidth: 1))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            .padding(14)
            .premiumCard()
        }
        .padding(.horizontal, 18)
    }

    private var suggestedTags: [String] {
        let existing = Habit.distinctRoutineTags(in: allHabits)
        if !existing.isEmpty { return existing }
        return presetTags
    }

    // MARK: - Time + Weekdays
    private var timeAndDaysCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Eyebrow(text: "When")
                .padding(.leading, 4)

            VStack(spacing: 14) {
                HStack {
                    HStack(spacing: 8) {
                        Image(systemName: "clock")
                            .font(.system(size: 13))
                            .foregroundStyle(AppColors.ink2)
                        Text("Start time")
                            .font(.system(size: 13))
                            .foregroundStyle(AppColors.ink2)
                    }
                    Spacer()
                    DatePicker("", selection: $time, displayedComponents: .hourAndMinute)
                        .labelsHidden()
                        .tint(accent)
                }

                Divider().background(AppColors.lineSoft)

                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Repeat on")
                            .font(.system(size: 13))
                            .foregroundStyle(AppColors.ink2)
                        Spacer()
                        Text(weekdaySummary)
                            .font(.system(size: 11.5, weight: .semibold))
                            .foregroundStyle(AppColors.ink3)
                    }

                    HStack(spacing: 6) {
                        ForEach(0..<7, id: \.self) { index in
                            let bit = 1 << index
                            let isOn = weekdayMask & bit != 0
                            Button {
                                Haptics.softTap()
                                weekdayMask ^= bit
                            } label: {
                                Text(weekdaySymbols[index])
                                    .font(.system(size: 12, weight: .semibold))
                                    .foregroundStyle(isOn ? AppColors.paperHi : AppColors.ink2)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 36)
                                    .background(
                                        Circle()
                                            .fill(isOn ? accent : Color.clear)
                                    )
                                    .overlay(
                                        Circle()
                                            .strokeBorder(isOn ? Color.clear : AppColors.line, lineWidth: 1)
                                    )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            .padding(14)
            .premiumCard()
        }
        .padding(.horizontal, 18)
    }

    private var weekdaySummary: String {
        let count = (0..<7).filter { weekdayMask & (1 << $0) != 0 }.count
        switch count {
        case 7: return "Every day"
        case 0: return "Pick at least one"
        case 5 where weekdayMask == 0b0111110: return "Weekdays"
        case 2 where weekdayMask == 0b1000001: return "Weekends"
        default: return "\(count) days"
        }
    }

    // MARK: - Linked goal
    private var linkedGoalCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Eyebrow(text: "Linked goal (optional)")
                .padding(.leading, 4)

            Menu {
                Button("No linked goal") { linkedGoalId = nil }
                ForEach(eligibleGoals) { goal in
                    Button("\(goal.category.title) · \(goal.title)") {
                        linkedGoalId = goal.id
                    }
                }
            } label: {
                HStack {
                    Text(linkedGoalDisplayName)
                        .font(.system(size: 13.5, weight: .semibold))
                        .foregroundStyle(linkedGoalId == nil ? AppColors.ink3 : AppColors.ink)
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
        .padding(.horizontal, 18)
    }

    private var eligibleGoals: [Goal] {
        goals.filter { !$0.isCompleted }
    }

    private var linkedGoalDisplayName: String {
        if let id = linkedGoalId, let goal = goals.first(where: { $0.id == id }) {
            return goal.title
        }
        return "No linked goal"
    }

    // MARK: - Reminder toggle
    private var reminderToggleCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Eyebrow(text: "Reminder")
                .padding(.leading, 4)

            HStack(spacing: 14) {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(AppColors.ink.opacity(0.04))
                    .frame(width: 32, height: 32)
                    .overlay(
                        Image(systemName: "bell.fill")
                            .font(.system(size: 13))
                            .foregroundStyle(AppColors.ink2)
                    )

                VStack(alignment: .leading, spacing: 2) {
                    Text("Send a reminder")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(AppColors.ink)
                    Text("A gentle nudge at the start time.")
                        .font(.system(size: 11.5))
                        .foregroundStyle(AppColors.ink3)
                }

                Spacer()

                Toggle("", isOn: $notificationsEnabled)
                    .labelsHidden()
                    .tint(accent)
            }
            .padding(14)
            .premiumCard()
        }
        .padding(.horizontal, 18)
    }

    // MARK: - Denied banner
    private var deniedBanner: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Reminders are off")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(AppColors.ink)
            Text("Notifications are disabled for \(AppBrand.name). Enable them in Settings to receive reminders.")
                .font(.system(size: 12))
                .foregroundStyle(AppColors.ink2)
            Button {
                #if canImport(UIKit)
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(url)
                }
                #endif
            } label: {
                Text("Open Settings")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(accent)
                    .padding(.top, 2)
            }
            .buttonStyle(.plain)
        }
        .padding(14)
        .premiumCard()
        .padding(.horizontal, 18)
    }

    // MARK: - Save
    private var saveButton: some View {
        PrimaryButton(title: habit == nil ? "Save habit" : "Update habit", systemImage: "checkmark") {
            Task { await save() }
        }
        .disabled(isSaveDisabled)
        .padding(.horizontal, 18)
        .padding(.top, 8)
    }

    private func save() async {
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedTag = routineTag.trimmingCharacters(in: .whitespacesAndNewlines)
        let scheduledMinutes = Habit.minutes(from: time)

        var permissionGrantedForReminder = true
        if notificationsEnabled {
            let status = await NotificationService.authorizationStatus()
            switch status {
            case .notDetermined:
                let granted = await NotificationService.requestAuthorization()
                permissionGrantedForReminder = granted
                if !granted { permissionDeniedNotice = true }
            case .denied:
                permissionGrantedForReminder = false
                permissionDeniedNotice = true
            default:
                permissionGrantedForReminder = true
            }
        }

        let savedHabit: Habit
        if let habit {
            habit.title = trimmedTitle
            habit.category = category
            habit.routineTag = trimmedTag.isEmpty ? nil : trimmedTag
            habit.scheduledTimeMinutes = scheduledMinutes
            habit.weekdayMask = weekdayMask
            habit.linkedGoalId = linkedGoalId
            habit.notificationsEnabled = notificationsEnabled && permissionGrantedForReminder
            habit.updatedAt = .now
            savedHabit = habit
        } else {
            let newHabit = Habit(
                title: trimmedTitle,
                category: category,
                routineTag: trimmedTag.isEmpty ? nil : trimmedTag,
                scheduledTimeMinutes: scheduledMinutes,
                weekdayMask: weekdayMask,
                linkedGoalId: linkedGoalId,
                notificationsEnabled: notificationsEnabled && permissionGrantedForReminder
            )
            modelContext.insert(newHabit)
            savedHabit = newHabit
        }

        try? modelContext.save()
        Haptics.success()

        await NotificationService.reschedule(savedHabit)

        if permissionGrantedForReminder || !notificationsEnabled {
            dismiss()
        }
    }
}
