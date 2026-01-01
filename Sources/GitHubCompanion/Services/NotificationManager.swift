import AppKit
import Foundation
import UserNotifications

@MainActor
final class NotificationManager: NSObject, UNUserNotificationCenterDelegate {
    private var hasRequestedAuthorization = false
    private static var isRunningTests: Bool {
        NSClassFromString("XCTestCase") != nil
    }

    override init() {
        super.init()
        guard !Self.isRunningTests else { return }
        UNUserNotificationCenter.current().delegate = self
    }

    func requestAuthorizationIfNeeded() async {
        guard !Self.isRunningTests else { return }
        guard !hasRequestedAuthorization else { return }
        hasRequestedAuthorization = true
        do {
            UNUserNotificationCenter.current().delegate = self
            _ = try await UNUserNotificationCenter.current()
                .requestAuthorization(options: [.alert, .sound, .badge])
        } catch {
            return
        }
    }

    func send(title: String, body: String) {
        send(title: title, body: body, icon: nil)
    }

    func send(title: String, body: String, icon: NotificationIcon?) {
        guard !Self.isRunningTests else { return }
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        content.interruptionLevel = .active
        if let icon, let attachment = makeAttachment(for: icon) {
            content.attachments = [attachment]
        }

        let request = UNNotificationRequest(
            identifier: UUID().uuidString,
            content: content,
            trigger: nil
        )

        Task {
            let settings = await UNUserNotificationCenter.current().notificationSettings()
            guard settings.authorizationStatus == .authorized else { return }
            try? await UNUserNotificationCenter.current().add(request)
        }
    }

    func notificationAuthorizationStatus() async -> UNAuthorizationStatus {
        let settings = await UNUserNotificationCenter.current().notificationSettings()
        return settings.authorizationStatus
    }

    nonisolated func userNotificationCenter(
        _: UNUserNotificationCenter,
        willPresent _: UNNotification
    ) async -> UNNotificationPresentationOptions {
        [.banner, .list, .sound]
    }
}

enum NotificationIcon {
    case failingChecks
    case actionsFailed

    var symbolName: String {
        switch self {
        case .failingChecks:
            "xmark.circle.fill"
        case .actionsFailed:
            "bolt.fill"
        }
    }

    var color: NSColor {
        switch self {
        case .failingChecks:
            NSColor.systemRed
        case .actionsFailed:
            NSColor.systemOrange
        }
    }
}

private extension NotificationManager {
    func makeAttachment(for icon: NotificationIcon) -> UNNotificationAttachment? {
        let size = CGSize(width: 64, height: 64)
        guard let baseImage = NSImage(systemSymbolName: icon.symbolName, accessibilityDescription: nil) else {
            return nil
        }
        let tinted = NSImage(size: size)
        tinted.lockFocus()
        icon.color.set()
        baseImage.draw(in: CGRect(origin: .zero, size: size), from: .zero, operation: .sourceIn, fraction: 1)
        tinted.unlockFocus()

        guard let tiff = tinted.tiffRepresentation,
              let rep = NSBitmapImageRep(data: tiff),
              let pngData = rep.representation(using: .png, properties: [:])
        else {
            return nil
        }

        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("GitHubCompanionNotifications", isDirectory: true)
        try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let fileURL = directory.appendingPathComponent("\(UUID().uuidString).png")
        do {
            try pngData.write(to: fileURL, options: [.atomic])
            return try UNNotificationAttachment(identifier: "icon", url: fileURL, options: nil)
        } catch {
            return nil
        }
    }
}
