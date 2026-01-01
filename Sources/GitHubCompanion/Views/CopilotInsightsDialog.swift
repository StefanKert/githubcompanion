import SwiftUI

struct CopilotInsightsDialog: View {
    @Bindable var appState: AppState
    @Environment(\.openURL) private var openURL

    var body: some View {
        ZStack {
            AppBackground()

            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    header
                    adoptionSummary
                    powerUsersSection
                    seatListSection
                }
                .padding(24)
            }
        }
        .task(id: appState.copilotReportingOrganization()) {
            await appState.refreshCopilotSeats()
        }
    }
}

private extension CopilotInsightsDialog {
    var header: some View {
        HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Copilot Insights")
                    .font(AppTheme.titleFont)
                    .foregroundStyle(AppTheme.textPrimary)
                Text(appState.copilotReportingOrganization() ?? "Select an org in Settings")
                    .font(AppTheme.bodyFont)
                    .foregroundStyle(AppTheme.textSecondary)
            }

            Spacer()

            Button {
                Task {
                    await appState.refreshCopilotSeats()
                }
            } label: {
                Label("Refresh", systemImage: "arrow.clockwise")
            }
            .buttonStyle(CapsuleButtonStyle(tint: AppTheme.accent))
        }
    }

    var adoptionSummary: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Adoption Summary")
                .font(AppTheme.headlineFont)
                .foregroundStyle(AppTheme.textPrimary)

            if let usage = appState.copilotUsage {
                let metrics = usage.metrics(for: appState.copilotUsageDays())
                HStack(spacing: 12) {
                    StatBadge(title: "Accept", value: metrics.acceptanceRate.formatted(.percent))
                    StatBadge(title: "Active", value: seatPercentLabel(metrics.activeSeatPercent))
                    StatBadge(title: "Engaged", value: seatPercentLabel(metrics.engagedSeatPercent))
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            } else {
                Text("Copilot usage metrics are unavailable.")
                    .font(AppTheme.bodyFont)
                    .foregroundStyle(AppTheme.textSecondary)
            }
        }
        .panelBackground()
    }

    var powerUsersSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Power Users")
                .font(AppTheme.headlineFont)
                .foregroundStyle(AppTheme.textPrimary)
            Text("Top 10 by most recent Copilot activity.")
                .font(AppTheme.captionFont)
                .foregroundStyle(AppTheme.textSecondary)

            if appState.copilotSeatIsLoading {
                ProgressView()
                    .tint(AppTheme.accent)
            } else if let error = appState.copilotSeatLastError {
                Text(error)
                    .font(AppTheme.bodyFont)
                    .foregroundStyle(AppTheme.textSecondary)
            } else if powerUsers.isEmpty {
                Text("No active Copilot seat activity found.")
                    .font(AppTheme.bodyFont)
                    .foregroundStyle(AppTheme.textSecondary)
            } else {
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(Array(powerUsers.enumerated()), id: \.offset) { index, seat in
                        HStack(spacing: 10) {
                            Text("\(index + 1).")
                                .font(AppTheme.captionFont)
                                .foregroundStyle(AppTheme.textSecondary)
                                .frame(width: 24, alignment: .trailing)
                            seatUserLabel(seat)
                            Spacer()
                            Text(activityLabel(for: seat))
                                .font(AppTheme.captionFont)
                                .foregroundStyle(AppTheme.textSecondary)
                        }
                    }
                }
            }
        }
        .panelBackground()
    }

    var seatListSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Seat Activity")
                .font(AppTheme.headlineFont)
                .foregroundStyle(AppTheme.textPrimary)
            Text("Per-user Copilot seat status and recent activity.")
                .font(AppTheme.captionFont)
                .foregroundStyle(AppTheme.textSecondary)

            if appState.copilotSeatIsLoading {
                ProgressView()
                    .tint(AppTheme.accent)
            } else if let error = appState.copilotSeatLastError {
                Text(error)
                    .font(AppTheme.bodyFont)
                    .foregroundStyle(AppTheme.textSecondary)
            } else if appState.copilotSeatAssignments.isEmpty {
                Text("No Copilot seats found.")
                    .font(AppTheme.bodyFont)
                    .foregroundStyle(AppTheme.textSecondary)
            } else {
                VStack(spacing: 10) {
                    ForEach(appState.copilotSeatAssignments, id: \.self) { seat in
                        HStack(spacing: 12) {
                            seatUserLabel(seat)
                            VStack(alignment: .leading, spacing: 4) {
                                Text(activityLabel(for: seat))
                                    .font(AppTheme.captionFont)
                                    .foregroundStyle(AppTheme.textSecondary)
                                if let editor = seat.lastActivityEditor, !editor.isEmpty {
                                    Text("Editor: \(editor)")
                                        .font(AppTheme.captionFont)
                                        .foregroundStyle(AppTheme.textSecondary)
                                }
                            }
                            Spacer()
                            Text(activityStatusLabel(for: seat))
                                .font(AppTheme.captionFont)
                                .foregroundStyle(activityStatusColor(for: seat))
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(
                                    Capsule()
                                        .fill(activityStatusColor(for: seat).opacity(0.12))
                                )
                        }
                        .padding(10)
                        .background(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .fill(AppTheme.panel)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                                        .stroke(AppTheme.panelStroke, lineWidth: 1)
                                )
                        )
                    }
                }
            }
        }
        .panelBackground()
    }

    var powerUsers: [CopilotSeatAssignment] {
        appState.copilotSeatAssignments
            .filter { $0.lastActivityAt != nil }
            .sorted { ($0.lastActivityAt ?? .distantPast) > ($1.lastActivityAt ?? .distantPast) }
            .prefix(10)
            .map(\.self)
    }

    func seatUserLabel(_ seat: CopilotSeatAssignment) -> some View {
        Button {
            if let urlString = seat.assignee?.htmlUrl, let url = URL(string: urlString) {
                openURL(url)
            }
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "person.circle.fill")
                    .foregroundStyle(AppTheme.textSecondary)
                Text(seat.assignee?.login ?? "Unknown")
                    .font(AppTheme.bodyFont)
                    .foregroundStyle(AppTheme.textPrimary)
            }
        }
        .buttonStyle(.plain)
    }

    func activityLabel(for seat: CopilotSeatAssignment) -> String {
        if let lastActivity = seat.lastActivityAt {
            return "Last activity \(lastActivity.formatted(date: .abbreviated, time: .omitted))"
        }
        return "No recent activity"
    }

    func activityStatusLabel(for seat: CopilotSeatAssignment) -> String {
        guard let lastActivity = seat.lastActivityAt else { return "Inactive" }
        let threshold = Calendar.current.date(byAdding: .day, value: -14, to: Date()) ?? Date()
        return lastActivity >= threshold ? "Active" : "Inactive"
    }

    func activityStatusColor(for seat: CopilotSeatAssignment) -> Color {
        activityStatusLabel(for: seat) == "Active" ? AppTheme.accent : AppTheme.textSecondary
    }

    func seatPercentLabel(_ value: Double?) -> String {
        guard let value else { return "n/a" }
        return value.formatted(.percent)
    }
}

private struct StatBadge: View {
    let title: String
    let value: String

    var body: some View {
        VStack(alignment: .trailing, spacing: 4) {
            Text(title)
                .font(AppTheme.captionFont)
                .foregroundStyle(AppTheme.textSecondary)
            Text(value)
                .font(AppTheme.headlineFont)
                .foregroundStyle(AppTheme.textPrimary)
        }
        .padding(.vertical, 6)
        .padding(.horizontal, 10)
        .background(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(AppTheme.panel)
                .overlay(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .stroke(AppTheme.panelStroke, lineWidth: 1)
                )
        )
    }
}
