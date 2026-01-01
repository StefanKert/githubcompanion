import SwiftUI

struct AttentionSectionCardView: View {
    @Bindable var appState: AppState
    let kind: AttentionKind
    let items: [AttentionItem]
    let showsActions: Bool
    let maxItems: Int?

    var body: some View {
        let visibleItems = maxItems.map { Array(items.prefix($0)) } ?? items
        VStack(alignment: .leading, spacing: 14) {
            header(visibleCount: visibleItems.count)

            VStack(spacing: 12) {
                ForEach(visibleItems) { item in
                    AttentionRowView(
                        appState: appState,
                        item: item,
                        showsActions: showsActions
                    )
                }
            }
        }
        .panelBackground()
    }

    private func header(visibleCount: Int) -> some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(kind.accentColor.opacity(0.18))
                Image(systemName: kind.iconName)
                    .foregroundStyle(kind.accentColor)
            }
            .frame(width: 28, height: 28)

            VStack(alignment: .leading, spacing: 2) {
                Text(kind.rawValue)
                    .font(AppTheme.headlineFont)
                    .foregroundStyle(AppTheme.textPrimary)
                Text(itemCountLabel(visibleCount: visibleCount))
                    .font(AppTheme.captionFont)
                    .foregroundStyle(AppTheme.textSecondary)
            }

            Spacer()

            Text("\(items.count)")
                .font(AppTheme.captionFont)
                .foregroundStyle(kind.accentColor)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(
                    Capsule()
                        .fill(kind.accentColor.opacity(0.16))
                )
        }
    }

    private func itemCountLabel(visibleCount: Int) -> String {
        if maxItems != nil, items.count > visibleCount {
            return "Showing \(visibleCount) of \(items.count) items"
        }
        return items.count == 1 ? "1 item" : "\(items.count) items"
    }
}

struct AttentionRowView: View {
    @Bindable var appState: AppState
    let item: AttentionItem
    let showsActions: Bool

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            RoundedRectangle(cornerRadius: 4, style: .continuous)
                .fill(item.kind.accentColor)
                .frame(width: 4)

            VStack(alignment: .leading, spacing: 10) {
                Text(item.title)
                    .font(AppTheme.headlineFont)
                    .foregroundStyle(AppTheme.textPrimary)
                    .lineLimit(2)

                HStack(spacing: 8) {
                    AttentionMetaTag {
                        Label(item.repo, systemImage: "folder")
                            .labelStyle(.titleAndIcon)
                            .lineLimit(1)
                    }

                    AttentionMetaTag {
                        NotificationTypeBadge(type: item.subjectType)
                            .lineLimit(1)
                    }

                    AttentionMetaTag {
                        CreatorBadge(creator: item.creator)
                            .lineLimit(1)
                    }
                }
            }

            Spacer(minLength: 0)

            VStack(alignment: .trailing, spacing: 8) {
                Text(item.updatedAt.formatted(date: .abbreviated, time: .omitted))
                    .font(AppTheme.captionFont)
                    .foregroundStyle(AppTheme.textSecondary)

                if showsActions {
                    actionButtons
                }
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(Color.white.opacity(0.05))
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .stroke(Color.white.opacity(0.08), lineWidth: 1)
                )
        )
        .contextMenu {
            Button("Open") {
                Task {
                    await appState.openNotification(item)
                }
            }
            if item.kind == .failingChecks {
                Button("Open Checks") {
                    appState.openChecks(item)
                }
            }
            Button("Mark as Read") {
                Task {
                    await appState.markThreadRead(item)
                }
            }
            Button("Mute Thread") {
                Task {
                    await appState.muteThread(item)
                }
            }
        }
    }

    private var actionButtons: some View {
        HStack(spacing: 6) {
            ActionIconButton(systemName: "arrow.up.right.square") {
                Task {
                    await appState.openNotification(item)
                }
            }

            if item.kind == .failingChecks {
                ActionIconButton(systemName: "checkmark.seal") {
                    appState.openChecks(item)
                }
            }

            ActionIconButton(systemName: "checkmark.circle") {
                Task {
                    await appState.markThreadRead(item)
                }
            }

            ActionIconButton(systemName: "bell.slash") {
                Task {
                    await appState.muteThread(item)
                }
            }
        }
    }
}

struct AttentionMetaTag<Content: View>: View {
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        content
            .font(AppTheme.captionFont)
            .foregroundStyle(AppTheme.textSecondary)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(
                Capsule()
                    .fill(Color.white.opacity(0.06))
            )
    }
}

struct ActionIconButton: View {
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

struct AttentionEmptyCard: View {
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "sparkles")
                .foregroundStyle(AppTheme.accent)
            Text("No new notifications.")
                .font(AppTheme.bodyFont)
                .foregroundStyle(AppTheme.textSecondary)
        }
        .panelBackground()
    }
}
