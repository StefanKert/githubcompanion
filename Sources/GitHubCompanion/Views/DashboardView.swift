import Charts
import SwiftUI

struct DashboardView: View {
    @Bindable var appState: AppState

    var body: some View {
        ZStack {
            AppBackground()

            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    header
                    statsRow
                    CopilotUsageContainer(appState: appState)
                    ActionsHealthSection(appState: appState)
                    AttentionListView(appState: appState)
                    footer
                }
                .padding(24)
            }
        }
        .overlay(alignment: .top) {
            if let toastMessage = appState.toastMessage {
                ToastView(message: toastMessage)
                    .padding(.top, 12)
            }
        }
    }
}

private extension DashboardView {
    var header: some View {
        HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Attention Inbox")
                    .font(AppTheme.titleFont)
                    .foregroundStyle(AppTheme.textPrimary)
                Text("Focused work across your scope")
                    .font(AppTheme.bodyFont)
                    .foregroundStyle(AppTheme.textSecondary)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 10) {
                Text(appState.reportScope.organization ?? "All Orgs")
                    .font(AppTheme.bodyFont)
                    .foregroundStyle(AppTheme.textPrimary)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(
                        Capsule()
                            .fill(Color.white.opacity(0.08))
                    )
                    .overlay(
                        Capsule()
                            .stroke(Color.white.opacity(0.18), lineWidth: 1)
                    )

                Button {
                    appState.refreshNow()
                } label: {
                    Label("Refresh", systemImage: "arrow.clockwise")
                }
                .buttonStyle(CapsuleButtonStyle(tint: AppTheme.accent))
            }
        }
    }

    var statsRow: some View {
        let totalCount = appState.attentionItems.count
        let reviewCount = appState.attentionItems.count(where: { $0.kind == .reviewRequested })
        let mentionCount = appState.attentionItems.count(where: { $0.kind == .mention })

        return HStack(spacing: 16) {
            StatCard(title: "Total", value: "\(totalCount)", accent: AppTheme.accent)
            StatCard(title: "Reviews", value: "\(reviewCount)", accent: AttentionKind.reviewRequested.accentColor)
            StatCard(title: "Mentions", value: "\(mentionCount)", accent: AttentionKind.mention.accentColor)
        }
    }

    var footer: some View {
        HStack {
            if let lastRefresh = appState.lastRefresh {
                Text("Last refresh \(lastRefresh.formatted(date: .abbreviated, time: .shortened))")
                    .font(AppTheme.captionFont)
                    .foregroundStyle(AppTheme.textSecondary)
            }
            Spacer()
        }
        .padding(.top, 4)
    }
}

private struct StatCard: View {
    let title: String
    let value: String
    let accent: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(AppTheme.captionFont)
                .foregroundStyle(AppTheme.textSecondary)
            Text(value)
                .font(AppTheme.headlineFont)
                .foregroundStyle(AppTheme.textPrimary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(AppTheme.panel)
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(accent.opacity(0.4), lineWidth: 1)
                )
        )
    }
}

private struct CopilotUsageSection: View {
    let usage: CopilotUsage
    let days: [CopilotUsageDay]
    @Binding var timeRange: CopilotTimeRange
    @Environment(\.openWindow) private var openWindow

    var body: some View {
        let metrics = usage.metrics(for: days)
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Copilot Usage")
                        .font(AppTheme.headlineFont)
                        .foregroundStyle(AppTheme.textPrimary)
                    Text(usage.org)
                        .font(AppTheme.captionFont)
                        .foregroundStyle(AppTheme.textSecondary)
                }
                Spacer()
                HStack(spacing: 10) {
                    Button("Insights") {
                        openWindow(id: "copilot-insights")
                    }
                    .buttonStyle(GhostButtonStyle())
                    timeRangePicker
                }
            }

            HStack(spacing: 12) {
                StatBadge(title: "Accept", value: metrics.acceptanceRate.formatted(.percent))
                if let activePercent = metrics.activeSeatPercent {
                    StatBadge(title: "Active", value: activePercent.formatted(.percent))
                }
                if let engagedPercent = metrics.engagedSeatPercent {
                    StatBadge(title: "Engaged", value: engagedPercent.formatted(.percent))
                }
            }

            CopilotInsightsView(insights: usage.insights(for: days))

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
            .chartXAxis {
                AxisMarks(values: .automatic(desiredCount: 4))
            }
            .chartYAxis {
                AxisMarks(position: .leading)
            }
            .frame(height: 180)

            Chart(days, id: \.day) { day in
                BarMark(
                    x: .value("Day", day.day),
                    y: .value("Lines Suggested", day.totalLinesSuggested)
                )
                .foregroundStyle(AppTheme.accentSoft)
            }
            .chartXAxis {
                AxisMarks(values: .automatic(desiredCount: 4))
            }
            .chartYAxis {
                AxisMarks(position: .leading)
            }
            .frame(height: 120)

            Chart(usage.trend(for: days), id: \.day) { point in
                if let active = point.activeSeatPercent {
                    LineMark(
                        x: .value("Day", point.day),
                        y: .value("Active %", active)
                    )
                    .foregroundStyle(AppTheme.accent)
                }

                if let engaged = point.engagedSeatPercent {
                    LineMark(
                        x: .value("Day", point.day),
                        y: .value("Engaged %", engaged)
                    )
                    .foregroundStyle(AttentionKind.mention.accentColor)
                }
            }
            .chartXAxis {
                AxisMarks(values: .automatic(desiredCount: 4))
            }
            .chartYAxis {
                AxisMarks(position: .leading) { value in
                    AxisGridLine()
                    AxisValueLabel {
                        if let doubleValue = value.as(Double.self) {
                            Text(doubleValue.formatted(.percent))
                        }
                    }
                }
            }
            .frame(height: 140)
        }
        .panelBackground()
    }

    private var timeRangePicker: some View {
        HStack(spacing: 6) {
            ForEach(CopilotTimeRange.allCases) { range in
                Button(range.label) {
                    timeRange = range
                }
                .font(AppTheme.captionFont)
                .foregroundStyle(timeRange == range ? AppTheme.textPrimary : AppTheme.textSecondary)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(
                    Capsule()
                        .fill(timeRange == range ? AppTheme.accentSoft : Color.white.opacity(0.06))
                )
            }
        }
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

private struct CopilotUsageContainer: View {
    @Bindable var appState: AppState

    var body: some View {
        switch appState.copilotAccessState {
        case .loading:
            CopilotAccessCard(
                title: "Copilot Usage",
                message: "Checking org access…"
            )
        case .available:
            if let usage = appState.copilotUsage, !usage.days.isEmpty {
                CopilotUsageSection(
                    usage: usage,
                    days: appState.copilotUsageDays(),
                    timeRange: $appState.copilotTimeRange
                )
            }
        case .noAccess:
            CopilotAccessCard(
                title: "Copilot Usage",
                message: "Copilot usage is not enabled for this org.",
                guidanceItems: CopilotAccessGuidanceItems.noAccess
            )
        case .notAuthenticated:
            CopilotAccessCard(
                title: "Copilot Usage",
                message: "GitHub CLI auth is required to view Copilot metrics.",
                guidanceItems: CopilotAccessGuidanceItems.notAuthenticated
            )
        case let .error(message):
            CopilotAccessCard(
                title: "Copilot Usage",
                message: message
            )
        }
    }
}

private struct CopilotAccessCard: View {
    let title: String
    let message: String
    let guidanceItems: [String]

    init(title: String, message: String, guidanceItems: [String] = []) {
        self.title = title
        self.message = message
        self.guidanceItems = guidanceItems
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(AppTheme.headlineFont)
                .foregroundStyle(AppTheme.textPrimary)
            Text(message)
                .font(AppTheme.bodyFont)
                .foregroundStyle(AppTheme.textSecondary)
            if !guidanceItems.isEmpty {
                CopilotAccessGuidance(items: guidanceItems)
            }
        }
        .panelBackground()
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
