import SwiftData
import SwiftUI

struct HabitsListView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @Query(sort: \Habit.scheduledTimeMinutes) private var habits: [Habit]

    @State private var filter: Filter = .all
    @State private var showCreate = false

    enum Filter: String, CaseIterable, Identifiable {
        case all
        case byRoutine
        case archived

        var id: String { rawValue }
        var title: String {
            switch self {
            case .all: "All"
            case .byRoutine: "By routine"
            case .archived: "Archived"
            }
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                appBar
                intro
                filterChips
                content
            }
            .padding(.bottom, 30)
        }
        .scrollIndicators(.hidden)
        .navigationBarHidden(true)
        .screenBackground()
        .sheet(isPresented: $showCreate) {
            NavigationStack {
                CreateEditHabitView()
            }
        }
        .navigationDestination(for: UUID.self) { habitId in
            if let habit = habits.first(where: { $0.id == habitId }) {
                HabitDetailView(habit: habit)
            }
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
                Eyebrow(text: "Daily tracker")
                Text("Habits")
                    .font(.serif(20))
                    .tracking(-0.1)
                    .foregroundStyle(AppColors.ink)
            }
            .frame(maxWidth: .infinity)

            Button {
                Haptics.softTap()
                showCreate = true
            } label: {
                Image(systemName: "plus")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(AppColors.ink)
                    .frame(width: 32, height: 32)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 18)
        .padding(.top, 8)
    }

    // MARK: - Intro
    private var intro: some View {
        VStack(alignment: .leading, spacing: 6) {
            (Text("The shape of your ") + Text("everyday").italic() + Text("."))
                .font(.serif(24))
                .tracking(-0.2)
                .foregroundStyle(AppColors.ink)
                .lineSpacing(2)

            EditorialBody(
                text: "Each habit fires at its time on the days you pick. Tag them into routines if you'd like to see them grouped.",
                size: 13
            )
        }
        .padding(.horizontal, 22)
        .padding(.top, 4)
    }

    // MARK: - Filter chips
    private var filterChips: some View {
        FlowLayout(spacing: 8) {
            ForEach(Filter.allCases) { option in
                let isActive = option == filter
                Button {
                    Haptics.softTap()
                    filter = option
                } label: {
                    Text(option.title)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(isActive ? AppColors.ink : AppColors.ink2)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(
                            Capsule()
                                .fill(isActive ? AppColors.paperHi : AppColors.paper)
                        )
                        .overlay(
                            Capsule()
                                .strokeBorder(isActive ? AppColors.ink.opacity(0.18) : AppColors.line, lineWidth: 1)
                        )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 18)
    }

    // MARK: - Content
    @ViewBuilder
    private var content: some View {
        let filtered = filteredHabits
        if filtered.isEmpty {
            emptyState
        } else if filter == .byRoutine {
            byRoutineList(filtered)
        } else {
            flatList(filtered)
        }
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "moon.stars")
                .font(.system(size: 28))
                .foregroundStyle(AppColors.ink2)
            Text(filter == .archived ? "Nothing archived." : "No habits yet.")
                .font(.serif(18))
                .foregroundStyle(AppColors.ink)
            Text(filter == .archived ? "Habits you archive will appear here." : "Add a small recurring habit. It will appear on Today's plan.")
                .font(.system(size: 12.5))
                .foregroundStyle(AppColors.ink2)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)
            if filter != .archived {
                Button {
                    showCreate = true
                } label: {
                    Text("Add your first habit")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(AppColors.paperHi)
                        .padding(.horizontal, 18)
                        .padding(.vertical, 10)
                        .background(Capsule().fill(AppColors.ink))
                }
                .buttonStyle(.plain)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 30)
        .padding(.horizontal, 18)
        .premiumCard()
        .padding(.horizontal, 18)
    }

    private func flatList(_ habits: [Habit]) -> some View {
        VStack(spacing: 0) {
            ForEach(Array(habits.enumerated()), id: \.element.id) { index, habit in
                row(for: habit, isLast: index == habits.count - 1)
            }
        }
        .premiumCard()
        .padding(.horizontal, 18)
    }

    private func byRoutineList(_ habits: [Habit]) -> some View {
        let grouped = Dictionary(grouping: habits) { habit -> String in
            let tag = habit.routineTag?.trimmingCharacters(in: .whitespacesAndNewlines)
            return (tag?.isEmpty ?? true) ? "Untagged" : tag!
        }
        let keys = grouped.keys.sorted { lhs, rhs in
            if lhs == "Untagged" { return false }
            if rhs == "Untagged" { return true }
            return lhs < rhs
        }

        return VStack(alignment: .leading, spacing: 14) {
            ForEach(keys, id: \.self) { key in
                let rows = grouped[key] ?? []
                VStack(alignment: .leading, spacing: 8) {
                    Eyebrow(text: key)
                        .padding(.leading, 22)
                    VStack(spacing: 0) {
                        ForEach(Array(rows.enumerated()), id: \.element.id) { index, habit in
                            row(for: habit, isLast: index == rows.count - 1)
                        }
                    }
                    .premiumCard()
                    .padding(.horizontal, 18)
                }
            }
        }
    }

    private func row(for habit: Habit, isLast: Bool) -> some View {
        NavigationLink(value: habit.id) {
            VStack(spacing: 0) {
                HStack(spacing: 14) {
                    VStack(alignment: .leading, spacing: 4) {
                        Eyebrow(text: habit.formattedTime(), color: habit.category.accentColor)
                        Text(habit.title)
                            .font(.system(size: 14.5, weight: .semibold))
                            .foregroundStyle(habit.isArchived ? AppColors.ink2 : AppColors.ink)
                            .lineLimit(1)
                        weekdayDots(for: habit)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)

                    CategoryDot(category: habit.category, size: 10)

                    Image(systemName: "chevron.right")
                        .font(.system(size: 11))
                        .foregroundStyle(AppColors.ink3)
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 14)

                if !isLast {
                    Rectangle()
                        .fill(AppColors.lineSoft)
                        .frame(height: 1)
                        .padding(.horizontal, 18)
                }
            }
        }
        .buttonStyle(.plain)
    }

    private func weekdayDots(for habit: Habit) -> some View {
        HStack(spacing: 4) {
            ForEach(habit.weekdayDots(), id: \.weekday) { dot in
                Circle()
                    .fill(dot.isOn ? habit.category.accentColor : AppColors.ink.opacity(0.08))
                    .frame(width: 6, height: 6)
            }
            Text(weekdaySummary(for: habit))
                .font(.system(size: 10.5))
                .foregroundStyle(AppColors.ink3)
                .padding(.leading, 6)
        }
    }

    private func weekdaySummary(for habit: Habit) -> String {
        let count = (1...7).filter { habit.isScheduled(on: $0) }.count
        switch count {
        case 7: return "Every day"
        case 0: return "Off"
        default: return "\(count) days"
        }
    }

    private var filteredHabits: [Habit] {
        switch filter {
        case .all: return habits.filter { !$0.isArchived }
        case .byRoutine: return habits.filter { !$0.isArchived }
        case .archived: return habits.filter { $0.isArchived }
        }
    }
}
