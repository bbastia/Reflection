import Foundation
import UserNotifications

extension Notification.Name {
    static let habitNotificationTapped = Notification.Name("habitNotificationTapped")
}

@MainActor
final class HabitNotificationDelegate: NSObject, UNUserNotificationCenterDelegate {
    static let shared = HabitNotificationDelegate()

    func register() {
        UNUserNotificationCenter.current().delegate = self
    }

    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        completionHandler([.banner, .sound, .badge])
    }

    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        let identifier = response.notification.request.identifier
        Task { @MainActor in
            if let habitID = NotificationService.habitID(fromNotificationIdentifier: identifier) {
                NotificationCenter.default.post(
                    name: .habitNotificationTapped,
                    object: nil,
                    userInfo: ["habitId": habitID]
                )
            }
            completionHandler()
        }
    }
}
