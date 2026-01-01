import SwiftUI

struct CopilotInsightsView: View {
    let insights: [CopilotUsageInsight]

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Insights")
                .font(AppTheme.headlineFont)
                .foregroundStyle(AppTheme.textPrimary)

            ForEach(insights, id: \.self) { insight in
                HStack(spacing: 10) {
                    Image(systemName: insightIcon(for: insight.severity))
                        .foregroundStyle(insightColor(for: insight.severity))
                    VStack(alignment: .leading, spacing: 4) {
                        Text(insight.title)
                            .font(AppTheme.bodyFont)
                            .foregroundStyle(AppTheme.textPrimary)
                        Text(insight.detail)
                            .font(AppTheme.captionFont)
                            .foregroundStyle(AppTheme.textSecondary)
                    }
                }
            }
        }
    }

    private func insightIcon(for severity: CopilotUsageInsight.Severity) -> String {
        switch severity {
        case .info:
            "sparkles"
        case .warning:
            "exclamationmark.triangle.fill"
        }
    }

    private func insightColor(for severity: CopilotUsageInsight.Severity) -> Color {
        switch severity {
        case .info:
            AppTheme.accent
        case .warning:
            AttentionKind.failingChecks.accentColor
        }
    }
}
