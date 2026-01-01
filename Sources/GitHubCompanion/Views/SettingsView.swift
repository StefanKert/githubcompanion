import SwiftUI

struct SettingsView: View {
    @Bindable var appState: AppState

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("Settings")
                .font(AppTheme.titleFont)
                .foregroundStyle(AppTheme.textPrimary)

            VStack(alignment: .leading, spacing: 10) {
                Text("Auto Refresh")
                    .font(AppTheme.headlineFont)
                    .foregroundStyle(AppTheme.textPrimary)

                Text("Check GitHub notifications every \(appState.refreshIntervalMinutes) minutes.")
                    .font(AppTheme.bodyFont)
                    .foregroundStyle(AppTheme.textSecondary)

                Stepper(value: $appState.refreshIntervalMinutes, in: 1 ... 60, step: 1) {
                    Text("Interval")
                        .font(AppTheme.bodyFont)
                        .foregroundStyle(AppTheme.textSecondary)
                }
            }
            .panelBackground()

            VStack(alignment: .leading, spacing: 10) {
                Text("Notifications")
                    .font(AppTheme.headlineFont)
                    .foregroundStyle(AppTheme.textPrimary)

                Toggle(isOn: $appState.notificationsEnabled) {
                    Text("Enable alerts for failing checks")
                        .font(AppTheme.bodyFont)
                        .foregroundStyle(AppTheme.textSecondary)
                }
                .toggleStyle(.switch)

                Toggle(isOn: $appState.actionsAlertsEnabled) {
                    Text("Enable alerts for failing Actions runs")
                        .font(AppTheme.bodyFont)
                        .foregroundStyle(AppTheme.textSecondary)
                }
                .toggleStyle(.switch)

                Button("Test Actions Alert") {
                    Task {
                        await appState.testActionsAlert()
                        await appState.verifyNotificationAuthorization()
                    }
                }
                .buttonStyle(GhostButtonStyle())

                Button("Open Notification Settings") {
                    appState.openNotificationSettings()
                }
                .buttonStyle(GhostButtonStyle())
            }
            .panelBackground()

            VStack(alignment: .leading, spacing: 10) {
                Text("Reporting Scope")
                    .font(AppTheme.headlineFont)
                    .foregroundStyle(AppTheme.textPrimary)

                Text("Choose which organization to use for Copilot reporting.")
                    .font(AppTheme.bodyFont)
                    .foregroundStyle(AppTheme.textSecondary)

                Menu {
                    Button("All Orgs") {
                        appState.setReportOrganization(nil)
                    }
                    ForEach(appState.reportOrganizations, id: \.login) { org in
                        Button(org.name ?? org.login) {
                            appState.setReportOrganization(org.login)
                        }
                    }
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "building.2")
                            .font(.system(size: 11, weight: .semibold))
                        Text(appState.reportScope.organization ?? "All Orgs")
                            .font(AppTheme.bodyFont)
                    }
                    .foregroundStyle(AppTheme.textPrimary)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(
                        Capsule()
                            .fill(Color.white.opacity(0.08))
                    )
                    .overlay(
                        Capsule()
                            .stroke(Color.white.opacity(0.2), lineWidth: 1)
                    )
                }
                .menuIndicator(.hidden)
            }
            .panelBackground()

            VStack(alignment: .leading, spacing: 10) {
                Text("Debug")
                    .font(AppTheme.headlineFont)
                    .foregroundStyle(AppTheme.textPrimary)

                Toggle(isOn: $appState.debugEnabled) {
                    Text("Enable debug logging")
                        .font(AppTheme.bodyFont)
                        .foregroundStyle(AppTheme.textSecondary)
                }
                .toggleStyle(.switch)

                if appState.debugEnabled {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 6) {
                            if appState.debugMessages.isEmpty {
                                Text("No debug entries yet.")
                                    .font(AppTheme.captionFont)
                                    .foregroundStyle(AppTheme.textSecondary)
                            }
                            ForEach(appState.debugMessages, id: \.self) { message in
                                Text(message)
                                    .font(AppTheme.captionFont)
                                    .foregroundStyle(AppTheme.textSecondary)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }
                        }
                    }
                    .frame(maxHeight: 160)

                    HStack {
                        Spacer()
                        Button("Clear Logs") {
                            appState.debugMessages.removeAll()
                        }
                        .buttonStyle(GhostButtonStyle())
                    }
                }
            }
            .panelBackground()

            Spacer()
        }
        .padding(24)
        .background(AppBackground())
        .overlay(alignment: .top) {
            if let toastMessage = appState.toastMessage {
                SettingsToastView(message: toastMessage)
                    .padding(.top, 12)
            }
        }
    }
}

private struct SettingsToastView: View {
    let message: String

    var body: some View {
        Text(message)
            .font(AppTheme.captionFont)
            .foregroundStyle(AppTheme.textPrimary)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(
                Capsule()
                    .fill(Color.black.opacity(0.7))
            )
            .overlay(
                Capsule()
                    .stroke(Color.white.opacity(0.2), lineWidth: 1)
            )
    }
}
