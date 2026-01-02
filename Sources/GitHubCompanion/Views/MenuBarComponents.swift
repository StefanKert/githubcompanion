import Charts
import SwiftUI

struct CopilotMiniUsageCard: View {
    let usage: CopilotUsage
    let days: [CopilotUsageDay]

    var body: some View {
        let metrics = usage.metrics(for: days)
        VStack(alignment: .leading, spacing: 10) {
            SectionHeader(
                title: "Copilot Usage",
                subtitle: usage.org,
                accessoryText: nil,
                accessoryColor: nil,
                iconName: "chart.line.uptrend.xyaxis"
            )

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

struct StatPill: View {
    let label: String
    let value: String
    let accent: Color?

    init(label: String, value: String, accent: Color? = nil) {
        self.label = label
        self.value = value
        self.accent = accent
    }

    var body: some View {
        let fill = accent?.opacity(0.18) ?? Color.white.opacity(0.06)
        let stroke = accent?.opacity(0.35) ?? Color.white.opacity(0.12)

        HStack(spacing: 6) {
            Text(label)
                .font(AppTheme.captionFont)
                .foregroundStyle(AppTheme.textSecondary)
            Text(value)
                .font(AppTheme.headlineFont)
                .foregroundStyle(AppTheme.textPrimary)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(
            Capsule()
                .fill(fill)
        )
        .overlay(
            Capsule()
                .stroke(stroke, lineWidth: 1)
        )
    }
}

struct MetricOverviewCard: View {
    let title: String
    let value: String
    let accent: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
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
                .fill(Color.white.opacity(0.05))
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(accent.opacity(0.35), lineWidth: 1)
                )
        )
        .overlay(alignment: .topLeading) {
            Rectangle()
                .fill(accent)
                .frame(height: 2)
                .clipShape(Capsule())
                .padding(.horizontal, 12)
                .padding(.top, 6)
        }
    }
}

struct MetricChip: View {
    let label: String
    let value: String
    let accent: Color

    var body: some View {
        HStack(spacing: 6) {
            Circle()
                .fill(accent)
                .frame(width: 6, height: 6)
            Text(label)
                .font(AppTheme.captionFont)
                .foregroundStyle(AppTheme.textSecondary)
            Text(value)
                .font(AppTheme.captionFont)
                .foregroundStyle(AppTheme.textPrimary)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(
            Capsule()
                .fill(Color.white.opacity(0.05))
        )
        .overlay(
            Capsule()
                .stroke(Color.white.opacity(0.12), lineWidth: 1)
        )
    }
}

struct StatTile: View {
    let label: String
    let value: String
    let accent: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(AppTheme.captionFont)
                .foregroundStyle(AppTheme.textSecondary)
            Text(value)
                .font(AppTheme.headlineFont)
                .foregroundStyle(AppTheme.textPrimary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(10)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(Color.white.opacity(0.04))
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .stroke(accent.opacity(0.35), lineWidth: 1)
                )
        )
        .overlay(alignment: .topLeading) {
            Rectangle()
                .fill(accent)
                .frame(height: 2)
                .clipShape(Capsule())
                .padding(.horizontal, 10)
                .padding(.top, 6)
        }
    }
}

struct SectionHeader: View {
    let title: String
    let subtitle: String?
    let accessoryText: String?
    let accessoryColor: Color?
    let iconName: String?

    var body: some View {
        HStack(spacing: 10) {
            if let iconName {
                ZStack {
                    Circle()
                        .fill(AppTheme.accentSoft)
                    Image(systemName: iconName)
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(AppTheme.accent)
                }
                .frame(width: 22, height: 22)
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(AppTheme.headlineFont)
                    .foregroundStyle(AppTheme.textPrimary)
                if let subtitle {
                    Text(subtitle)
                        .font(AppTheme.captionFont)
                        .foregroundStyle(AppTheme.textSecondary)
                }
            }
            Spacer()
            if let accessoryText {
                let color = accessoryColor ?? AppTheme.textSecondary
                Text(accessoryText)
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
    }
}

struct IconActionButton: View {
    let systemName: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(AppTheme.textPrimary)
                .frame(width: 28, height: 28)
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
}

struct StatusDot: View {
    let color: Color

    var body: some View {
        Circle()
            .fill(color)
            .frame(width: 6, height: 6)
    }
}

struct AttentionCompactRow: View {
    let item: AttentionItem

    var body: some View {
        HStack(spacing: 10) {
            RoundedRectangle(cornerRadius: 2, style: .continuous)
                .fill(item.kind.accentColor.opacity(0.8))
                .frame(width: 3, height: 22)

            Image(systemName: item.kind.iconName)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(item.kind.accentColor)

            VStack(alignment: .leading, spacing: 4) {
                Text(item.title)
                    .font(AppTheme.bodyFont)
                    .foregroundStyle(AppTheme.textPrimary)
                    .lineLimit(1)
                HStack(spacing: 6) {
                    Text(item.repo)
                        .font(AppTheme.captionFont)
                        .foregroundStyle(AppTheme.textSecondary)
                        .lineLimit(1)
                    Text(item.updatedAt.formatted(date: .abbreviated, time: .omitted))
                        .font(AppTheme.captionFont)
                        .foregroundStyle(AppTheme.textSecondary)
                }
            }

            Spacer()
        }
        .padding(.vertical, 6)
    }
}

struct ListSurface: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(10)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(Color.white.opacity(0.03))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .stroke(Color.white.opacity(0.08), lineWidth: 1)
                    )
            )
    }
}

struct LightSurface: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(10)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(Color.white.opacity(0.04))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .stroke(Color.white.opacity(0.08), lineWidth: 1)
                    )
            )
    }
}

extension View {
    func lightSurface() -> some View {
        modifier(LightSurface())
    }

    func listSurface() -> some View {
        modifier(ListSurface())
    }
}
