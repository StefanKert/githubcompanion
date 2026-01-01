import AppKit
import UserNotifications

extension AppState {
    func verifyNotificationAuthorization() async {
        await notifier.requestAuthorizationIfNeeded()
        let status = await notifier.notificationAuthorizationStatus()
        if status != .authorized {
            showToast("Notifications disabled. Enable in System Settings > Notifications.")
        }
    }

    func openNotificationSettings() {
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.notifications") {
            NSWorkspace.shared.open(url)
        }
    }
}
