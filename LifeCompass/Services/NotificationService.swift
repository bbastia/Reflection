import Foundation
@preconcurrency import UserNotifications

@MainActor
enum NotificationService {
    nonisolated static let identifierPrefix = "habit."
    nonisolated static let followUpIdentifierPrefix = "compass.followup."
    static let pendingSoftCap = 60

    static func authorizationStatus() async -> UNAuthorizationStatus {
        await UNUserNotificationCenter.current().notificationSettings().authorizationStatus
    }

    @discardableResult
    static func requestAuthorization() async -> Bool {
        do {
            return try await UNUserNotificationCenter.current()
                .requestAuthorization(options: [.alert, .sound, .badge])
        } catch {
            return false
        }
    }

    @discardableResult
    static func reschedule(_ habit: Habit) async -> Int {
        cancel(habit)

        guard habit.notificationsEnabled, !habit.isArchived else { return 0 }
        guard canSchedule(for: await authorizationStatus()) else { return 0 }

        let calendar = Calendar.current
        let center = UNUserNotificationCenter.current()

        var scheduled = 0
        for weekday in 1...7 where habit.isScheduled(on: weekday) {
            var components = DateComponents()
            components.calendar = calendar
            components.hour = habit.scheduledHour
            components.minute = habit.scheduledMinute
            components.weekday = weekday

            let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)

            let content = UNMutableNotificationContent()
            content.title = habit.title
            content.body = body(for: habit)
            content.sound = .default
            content.userInfo = ["habitId": habit.id.uuidString]

            let identifier = "\(identifierPrefix)\(habit.id.uuidString).\(weekday)"
            let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)

            do {
                try await center.add(request)
                scheduled += 1
            } catch {
                continue
            }
        }
        return scheduled
    }

    static func cancel(_ habit: Habit) {
        let prefix = "\(identifierPrefix)\(habit.id.uuidString)."
        UNUserNotificationCenter.current().getPendingNotificationRequests { requests in
            let matching = requests.map(\.identifier).filter { $0.hasPrefix(prefix) }
            if matching.isEmpty { return }
            UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: matching)
        }
    }

    static func reconcile(habits: [Habit]) async {
        let activeHabits = habits.filter { !$0.isArchived && $0.notificationsEnabled }
        let known = Set(activeHabits.map(\.id.uuidString))
        let pending = await UNUserNotificationCenter.current().pendingNotificationRequests()

        let orphaned = pending.map(\.identifier).filter { id in
            guard id.hasPrefix(identifierPrefix) else { return false }
            let trimmed = id.dropFirst(identifierPrefix.count)
            let habitID = String(trimmed.prefix { $0 != "." })
            return !known.contains(habitID)
        }

        if !orphaned.isEmpty {
            UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: orphaned)
        }

        let recentHabits = activeHabits.sorted { $0.updatedAt > $1.updatedAt }
        var budget = pendingSoftCap
        for habit in recentHabits {
            let needed = (1...7).filter { habit.isScheduled(on: $0) }.count
            if needed <= budget {
                _ = await reschedule(habit)
                budget -= needed
            } else {
                cancel(habit)
            }
        }
    }

    static func habitID(fromNotificationIdentifier id: String) -> UUID? {
        guard id.hasPrefix(identifierPrefix) else { return nil }
        let trimmed = id.dropFirst(identifierPrefix.count)
        let uuidString = String(trimmed.prefix { $0 != "." })
        return UUID(uuidString: uuidString)
    }

    static func pendingCount() async -> Int {
        let pending = await UNUserNotificationCenter.current().pendingNotificationRequests()
        return pending.filter { $0.identifier.hasPrefix(identifierPrefix) }.count
    }

    static func makeFollowUpRequest(
        for experiment: CompassExperiment,
        calendar: Calendar = .current
    ) -> UNNotificationRequest {
        var components = calendar.dateComponents(
            [.year, .month, .day],
            from: experiment.experimentEnd
        )
        components.calendar = calendar
        components.timeZone = calendar.timeZone
        components.hour = 9
        components.minute = 0

        let content = UNMutableNotificationContent()
        content.title = "Your Compass follow-up is ready"
        content.body = "Review what happened and decide what belongs in your playbook."
        content.sound = .default
        content.userInfo = ["compassExperimentId": experiment.id.uuidString]

        return UNNotificationRequest(
            identifier: followUpIdentifier(for: experiment.id),
            content: content,
            trigger: UNCalendarNotificationTrigger(
                dateMatching: components,
                repeats: false
            )
        )
    }

    static func scheduleFollowUp(
        for experiment: CompassExperiment,
        calendar: Calendar = .current
    ) async throws {
        try await UNUserNotificationCenter.current().add(
            makeFollowUpRequest(for: experiment, calendar: calendar)
        )
    }

    static func cancelFollowUp(for experimentID: UUID) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(
            withIdentifiers: [followUpIdentifier(for: experimentID)]
        )
    }

    nonisolated static func managedNotificationIdentifiers(
        from identifiers: [String]
    ) -> [String] {
        identifiers.filter {
            $0.hasPrefix(identifierPrefix) || $0.hasPrefix(followUpIdentifierPrefix)
        }
    }

    nonisolated static func canSchedule(
        for status: UNAuthorizationStatus
    ) -> Bool {
        switch status {
        case .authorized, .provisional, .ephemeral:
            true
        case .notDetermined, .denied:
            false
        @unknown default:
            false
        }
    }

    static func cancelAllManaged() {
        let center = UNUserNotificationCenter.current()
        center.getPendingNotificationRequests { requests in
            let identifiers = managedNotificationIdentifiers(
                from: requests.map(\.identifier)
            )
            guard !identifiers.isEmpty else { return }
            center.removePendingNotificationRequests(withIdentifiers: identifiers)
        }
    }
}

private extension NotificationService {
    static func followUpIdentifier(for experimentID: UUID) -> String {
        "\(followUpIdentifierPrefix)\(experimentID.uuidString)"
    }

    static func body(for habit: Habit) -> String {
        let tag = habit.routineTag?.trimmingCharacters(in: .whitespacesAndNewlines)
        if let tag, !tag.isEmpty {
            return "Time for your \(tag.lowercased()) routine."
        }
        return "Small step. Right now."
    }
}
