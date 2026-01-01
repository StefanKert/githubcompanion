import SwiftUI

struct ActionsHealthSection: View {
    @Bindable var appState: AppState
    @Environment(\.openURL) private var openURL

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            header

            if appState.actionsIsLoading {
                HStack(spacing: 10) {
                    ProgressView()
                        .tint(AppTheme.accent)
                    Text("Syncing workflow runs…")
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
                VStack(spacing: 10) {
                    ForEach(appState.recentActionRuns(limit: 6), id: \.self) { summary in
                        ActionsRunRow(summary: summary)
                    }
                }
            }
        }
        .panelBackground()
    }

    var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 6) {
                Text("Actions Health")
                    .font(AppTheme.headlineFont)
                    .foregroundStyle(AppTheme.textPrimary)
                Text("Latest workflow runs across your repos")
                    .font(AppTheme.captionFont)
                    .foregroundStyle(AppTheme.textSecondary)
            }
            Spacer()
            let failingCount = appState.failingActionRuns().count
            Text("\(failingCount) failing")
                .font(AppTheme.captionFont)
                .foregroundStyle(failingCount > 0 ? AttentionKind.failingChecks.accentColor : AppTheme.textSecondary)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(
                    Capsule()
                        .fill(
                            (failingCount > 0 ? AttentionKind.failingChecks.accentColor : AppTheme.textSecondary)
                                .opacity(0.12)
                        )
                )
        }
    }
}

private struct ActionsRunRow: View {
    let summary: ActionRunSummary
    @Environment(\.openURL) private var openURL

    var body: some View {
        Button {
            openURL(summary.run.htmlUrl)
        } label: {
            HStack(spacing: 12) {
                StatusBadge(status: statusLabel, color: statusColor)
                VStack(alignment: .leading, spacing: 4) {
                    Text(summary.run.name ?? "Workflow run")
                        .font(AppTheme.bodyFont)
                        .foregroundStyle(AppTheme.textPrimary)
                        .lineLimit(1)
                    Text(summary.repo)
                        .font(AppTheme.captionFont)
                        .foregroundStyle(AppTheme.textSecondary)
                }
                Spacer()
                if let branch = summary.run.headBranch, !branch.isEmpty {
                    Text(branch)
                        .font(AppTheme.captionFont)
                        .foregroundStyle(AppTheme.textSecondary)
                }
            }
        }
        .buttonStyle(.plain)
        .padding(10)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(Color.white.opacity(0.04))
        )
    }

    var statusLabel: String {
        if let conclusion = summary.run.conclusion, !conclusion.isEmpty {
            return conclusion.replacingOccurrences(of: "_", with: " ").capitalized
        }
        return summary.run.status.capitalized
    }

    var statusColor: Color {
        if let conclusion = summary.run.conclusion {
            switch conclusion {
            case "success":
                return AppTheme.accent
            case "failure", "cancelled", "timed_out", "action_required":
                return AttentionKind.failingChecks.accentColor
            default:
                return AppTheme.textSecondary
            }
        }
        return AppTheme.textSecondary
    }
}

private struct StatusBadge: View {
    let status: String
    let color: Color

    var body: some View {
        Text(status)
            .font(AppTheme.captionFont)
            .foregroundStyle(color)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(
                Capsule()
                    .fill(color.opacity(0.12))
            )
    }
}
