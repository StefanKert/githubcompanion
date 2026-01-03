import AppKit
import SwiftUI

@main
struct GitHubCompanionApp: App {
    @State private var appState = AppState()

    init() {}

    var body: some Scene {
        MenuBarExtra("GitHub Companion") {
            MenuBarView(appState: appState)
        }
        .menuBarExtraStyle(.window)
        .commands {
            GitHubCommands()
        }

        Window("Dashboard", id: "dashboard") {
            DashboardView(appState: appState)
        }
        .defaultSize(width: 520, height: 640)

        Window("Settings", id: "settings") {
            SettingsView(appState: appState)
        }
        .defaultSize(width: 420, height: 420)

        Window("Copilot Insights", id: "copilot-insights") {
            CopilotInsightsDialog(appState: appState)
        }
        .defaultSize(width: 640, height: 720)
    }
}

private struct GitHubCommands: Commands {
    @Environment(\.openWindow) private var openWindow

    var body: some Commands {
        CommandMenu("GitHub Companion") {
            Button("Open Dashboard") {
                NSApp.activate(ignoringOtherApps: true)
                openWindow(id: "dashboard")
            }
            .keyboardShortcut("d", modifiers: [.command])

            Button("Open Settings") {
                NSApp.activate(ignoringOtherApps: true)
                openWindow(id: "settings")
            }
            .keyboardShortcut(",", modifiers: [.command])

            Button("Open Copilot Insights") {
                NSApp.activate(ignoringOtherApps: true)
                openWindow(id: "copilot-insights")
            }
            .keyboardShortcut("i", modifiers: [.command])

            Divider()

            Button("Refresh Now") {
                NotificationCenter.default.post(name: .refreshRequested, object: nil)
            }
            .keyboardShortcut("r", modifiers: [.command])
        }
    }
}

extension Notification.Name {
    static let refreshRequested = Notification.Name("refreshRequested")
}
