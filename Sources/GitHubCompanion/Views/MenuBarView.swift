import Charts
import SwiftUI

struct MenuBarView: View {
    @Bindable var appState: AppState
    @Environment(\.openWindow) private var openWindow

    var body: some View {
        ZStack {
            AppBackground()

            VStack(alignment: .leading, spacing: 16) {
                header
                statusCard
                actionsCard
                if let copilotUsage = appState.copilotUsage, !copilotUsage.days.isEmpty {
                    CopilotMiniUsageCard(
                        usage: copilotUsage,
                        days: appState.copilotUsageDays()
                    )
                }
                attentionCard
                actionRow
            }
            .padding(16)
        }
        .overlay(alignment: .top) {
            if let toastMessage = appState.toastMessage {
                ToastView(message: toastMessage)
                    .padding(.top, 8)
            }
        }
        .frame(width: 360)
    }
}

private extension MenuBarView {
    var header: some View {
        HStack(alignment: .top, spacing: 12) {
            GitHubLogoImage(size: 20)
                .foregroundStyle(AppTheme.textPrimary)

            VStack(alignment: .leading, spacing: 4) {
                Text("GitHub Companion")
                    .font(AppTheme.headlineFont)
                    .foregroundStyle(AppTheme.textPrimary)
                Text("Attention radar")
                    .font(AppTheme.bodyFont)
                    .foregroundStyle(AppTheme.textSecondary)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 6) {
                HStack(spacing: 6) {
                    Text(appState.reportScope.organization ?? "All Orgs")
                        .font(AppTheme.captionFont)
                        .foregroundStyle(AppTheme.textSecondary)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(
                            Capsule()
                                .fill(Color.white.opacity(0.08))
                        )

                    Text("Live")
                        .font(AppTheme.captionFont)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(
                            Capsule()
                                .fill(AppTheme.accentSoft)
                        )
                        .foregroundStyle(AppTheme.accent)

                    Button {
                        openWindowWithActivation(id: "settings")
                    } label: {
                        Image(systemName: "gearshape")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(AppTheme.textPrimary)
                            .frame(width: 22, height: 22)
                            .background(
                                Circle()
                                    .fill(Color.white.opacity(0.08))
                            )
                            .overlay(
                                Circle()
                                    .stroke(Color.white.opacity(0.18), lineWidth: 1)
                            )
                    }
                    .buttonStyle(.plain)
                }

                if let lastRefresh = appState.lastRefresh {
                    Text(lastRefresh.formatted(date: .abbreviated, time: .shortened))
                        .font(AppTheme.captionFont)
                        .foregroundStyle(AppTheme.textSecondary)
                }
            }
        }
    }

    var attentionCard: some View {
        let totalCount = appState.attentionSummary.reduce(0) { $0 + $1.1.count }
        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Today")
                    .font(AppTheme.captionFont)
                    .foregroundStyle(AppTheme.textSecondary)
                Spacer()
                Text("\(totalCount)")
                    .font(AppTheme.captionFont)
                    .foregroundStyle(AppTheme.textSecondary)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(
                        Capsule()
                            .fill(Color.white.opacity(0.12))
                    )
            }

            if totalCount == 0 {
                AttentionEmptyCard()
            } else {
                ForEach(appState.attentionSummary, id: \.0) { kind, items in
                    AttentionSectionCardView(
                        appState: appState,
                        kind: kind,
                        items: items,
                        showsActions: false,
                        maxItems: 3
                    )
                }
            }
        }
    }

    var actionsCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Actions")
                .font(AppTheme.captionFont)
                .foregroundStyle(AppTheme.textSecondary)

            if appState.actionsIsLoading {
                HStack(spacing: 8) {
                    ProgressView()
                        .scaleEffect(0.7)
                        .tint(AppTheme.accent)
                    Text("Checking workflow runs")
                        .font(AppTheme.bodyFont)
                        .foregroundStyle(AppTheme.textSecondary)
                }
            } else if let error = appState.actionsLastError {
                Text(error)
                    .font(AppTheme.bodyFont)
                    .foregroundStyle(AppTheme.textSecondary)
            } else if appState.actionsRunsByRepo.isEmpty {
                Text("No Actions data yet.")
                    .font(AppTheme.bodyFont)
                    .foregroundStyle(AppTheme.textSecondary)
            } else {
                let failures = appState.failingActionRuns()
                let latest = appState.recentActionRuns(limit: 1).first
                let failureColor = failures.isEmpty ? AppTheme.textSecondary : AttentionKind.failingChecks.accentColor
                HStack {
                    Text("\(failures.count) failing")
                        .font(AppTheme.captionFont)
                        .foregroundStyle(failureColor)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(
                            Capsule()
                                .fill(failureColor.opacity(0.12))
                        )
                    Spacer()
                    if let latest {
                        Text(latest.run.name ?? "Latest run")
                            .font(AppTheme.captionFont)
                            .foregroundStyle(AppTheme.textSecondary)
                            .lineLimit(1)
                    }
                }
            }
        }
        .panelBackground()
    }

    var statusCard: some View {
        HStack(spacing: 10) {
            if appState.isLoading {
                ProgressView()
                    .scaleEffect(0.7)
                    .tint(AppTheme.accent)
                Text("Syncing GitHub notifications")
                    .font(AppTheme.bodyFont)
                    .foregroundStyle(AppTheme.textSecondary)
            } else if let lastError = appState.lastError {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundStyle(AttentionKind.failingChecks.accentColor)
                Text(lastError)
                    .font(AppTheme.bodyFont)
                    .foregroundStyle(AppTheme.textSecondary)
                    .lineLimit(2)
            } else {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(AppTheme.accent)
                Text("GitHub notifications up to date")
                    .font(AppTheme.bodyFont)
                    .foregroundStyle(AppTheme.textSecondary)
            }
        }
        .panelBackground()
    }

    var actionRow: some View {
        HStack(spacing: 10) {
            Button("Open Dashboard") {
                openWindowWithActivation(id: "dashboard")
            }
            .buttonStyle(CapsuleButtonStyle(tint: AppTheme.accent))

            Button("Refresh") {
                appState.refreshNow()
            }
            .keyboardShortcut("r")
            .buttonStyle(GhostButtonStyle())

            Spacer()

            Button("Quit") {
                NSApplication.shared.terminate(nil)
            }
            .buttonStyle(GhostButtonStyle())
        }
    }
}

private struct CopilotMiniUsageCard: View {
    let usage: CopilotUsage
    let days: [CopilotUsageDay]

    var body: some View {
        let metrics = usage.metrics(for: days)
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Copilot Usage")
                        .font(AppTheme.bodyFont)
                        .foregroundStyle(AppTheme.textPrimary)
                    Text(usage.org)
                        .font(AppTheme.captionFont)
                        .foregroundStyle(AppTheme.textSecondary)
                }
                Spacer()
            }

            HStack(spacing: 10) {
                StatPill(label: "Accept", value: metrics.acceptanceRate.formatted(.percent))
                if let activePercent = metrics.activeSeatPercent {
                    StatPill(label: "Active", value: activePercent.formatted(.percent))
                }
            }

            Chart(days, id: \.day) { day in
                LineMark(
                    x: .value("Day", day.day),
                    y: .value("Suggestions", day.totalSuggestions)
                )
                .foregroundStyle(AppTheme.accent)

                LineMark(
                    x: .value("Day", day.day),
                    y: .value("Acceptances", day.totalAcceptances)
                )
                .foregroundStyle(AttentionKind.reviewRequested.accentColor)
            }
            .chartXAxis(.hidden)
            .chartYAxis(.hidden)
            .frame(height: 70)
        }
        .panelBackground()
    }
}

private struct StatPill: View {
    let label: String
    let value: String

    var body: some View {
        HStack(spacing: 6) {
            Text(label)
                .font(AppTheme.captionFont)
                .foregroundStyle(AppTheme.textSecondary)
            Text(value)
                .font(AppTheme.captionFont)
                .foregroundStyle(AppTheme.textPrimary)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(
            Capsule()
                .fill(Color.white.opacity(0.06))
        )
    }
}

private struct ToastView: View {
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

private extension MenuBarView {
    func openWindowWithActivation(id: String) {
        NSApp.activate(ignoringOtherApps: true)
        openWindow(id: id)
    }
}
