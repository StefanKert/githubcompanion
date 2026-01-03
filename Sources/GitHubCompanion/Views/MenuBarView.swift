import SwiftUI

struct MenuBarView: View {
    @Bindable var appState: AppState
    @Environment(\.openWindow) private var openWindow

    var body: some View {
        ZStack {
            AppBackground()
            VStack(alignment: .leading, spacing: 16) {
                header
                metricsRow
                statusLine
                errorDetailSection
                attentionSection
                footerSection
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
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 10) {
                GitHubLogoImage(size: 18)
                    .foregroundStyle(AppTheme.textPrimary)
                Text("Attention Inbox")
                    .font(AppTheme.titleFont)
                    .foregroundStyle(AppTheme.textPrimary)
                Spacer()
                Text(appState.reportScope.organization ?? "All Orgs")
                    .font(AppTheme.bodyFont)
                    .foregroundStyle(AppTheme.textPrimary)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(
                        Capsule()
                            .fill(Color.white.opacity(0.08))
                    )
                    .overlay(
                        Capsule()
                            .stroke(Color.white.opacity(0.18), lineWidth: 1)
                    )
            }

            HStack(spacing: 10) {
                Text("Focused work across your scope")
                    .font(AppTheme.bodyFont)
                    .foregroundStyle(AppTheme.textSecondary)
                Spacer()
                IconActionButton(systemName: "square.grid.2x2") {
                    openWindowWithActivation(id: "dashboard")
                }
                IconActionButton(systemName: "arrow.clockwise") {
                    appState.refreshNow()
                }
                IconActionButton(systemName: "gearshape") {
                    openWindowWithActivation(id: "settings")
                }
            }
        }
    }

    var metricsRow: some View {
        HStack(spacing: 8) {
            MetricChip(
                label: "Notifications",
                value: "\(appState.attentionItems.count)",
                accent: AppTheme.accent
            )
            MetricChip(
                label: "Assigned",
                value: issuesLabel(appState.assignedIssuesCount),
                accent: AttentionKind.mention.accentColor
            )
            MetricChip(
                label: "Open Issues",
                value: issuesLabel(appState.totalIssuesCount),
                accent: AttentionKind.reviewRequested.accentColor
            )
        }
    }

    var statusLine: some View {
        HStack(spacing: 8) {
            if appState.isLoading {
                StatusDot(color: AppTheme.accent)
                Text("Syncing notifications…")
                    .font(AppTheme.bodyFont)
                    .foregroundStyle(AppTheme.textSecondary)
            } else if let lastError = appState.lastError {
                StatusDot(color: AttentionKind.failingChecks.accentColor)
                Text(lastError)
                    .font(AppTheme.bodyFont)
                    .foregroundStyle(AppTheme.textSecondary)
                    .lineLimit(1)
            } else if let issuesLastError = appState.issuesLastError {
                StatusDot(color: AttentionKind.failingChecks.accentColor)
                Text(issuesLastError)
                    .font(AppTheme.bodyFont)
                    .foregroundStyle(AppTheme.textSecondary)
                    .lineLimit(1)
            } else {
                StatusDot(color: AppTheme.accent)
                Text("Notifications up to date")
                    .font(AppTheme.bodyFont)
                    .foregroundStyle(AppTheme.textSecondary)
            }
            Spacer()
            if let lastRefresh = appState.lastRefresh {
                Text(lastRefresh.formatted(date: .abbreviated, time: .shortened))
                    .font(AppTheme.captionFont)
                    .foregroundStyle(AppTheme.textSecondary)
            }
        }
        .padding(.horizontal, 2)
    }

    var errorDetailSection: some View {
        let errors: [(label: String, message: String)] = [
            appState.lastError.map { (label: "Notifications:", message: $0) },
            appState.issuesLastError.map { (label: "Issues:", message: $0) }
        ].compactMap(\.self)

        if errors.isEmpty {
            return AnyView(EmptyView())
        }

        return AnyView(
            VStack(alignment: .leading, spacing: 6) {
                ForEach(errors, id: \.label) { error in
                    Text("\(error.label) \(error.message)")
                        .font(AppTheme.bodyFont)
                        .foregroundStyle(AppTheme.textPrimary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .padding(10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(Color(red: 0.35, green: 0.08, blue: 0.08))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .stroke(Color.red.opacity(0.6), lineWidth: 1)
                    )
            )
        )
    }

    var attentionSection: some View {
        let items = appState.attentionItems
        let visibleItems = Array(items.prefix(6))
        let totalCount = items.count
        return VStack(alignment: .leading, spacing: 12) {
            SectionHeader(
                title: "Attention",
                subtitle: nil,
                accessoryText: "\(totalCount)",
                accessoryColor: totalCount == 0 ? AppTheme.textSecondary : AppTheme.accent,
                iconName: "bell.badge"
            )

            if visibleItems.isEmpty {
                HStack(spacing: 10) {
                    Image(systemName: "sparkles")
                        .foregroundStyle(AppTheme.accent)
                    Text("No new notifications.")
                        .font(AppTheme.bodyFont)
                        .foregroundStyle(AppTheme.textSecondary)
                }
            } else {
                VStack(spacing: 6) {
                    ForEach(visibleItems) { item in
                        AttentionCompactRow(item: item)
                    }
                }
            }
        }
        .listSurface()
    }

    var footerSection: some View {
        HStack {
            Spacer()
            Button("Quit") {
                NSApplication.shared.terminate(nil)
            }
            .buttonStyle(GhostButtonStyle())
        }
    }

    func issuesLabel(_ count: Int?) -> String {
        if appState.issuesIsLoading {
            return "…"
        }
        return count.map(String.init) ?? "—"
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
