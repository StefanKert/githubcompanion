import SwiftUI

struct AttentionListView: View {
    @Bindable var appState: AppState

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            if appState.isLoading {
                LoadingCard()
            } else if let lastError = appState.lastError {
                ErrorCard(message: lastError)
            } else if appState.attentionItems.isEmpty {
                AttentionEmptyCard()
            } else {
                ForEach(appState.attentionSummary, id: \.0) { kind, items in
                    AttentionSectionCardView(
                        appState: appState,
                        kind: kind,
                        items: items,
                        showsActions: true,
                        maxItems: nil
                    )
                }
            }
        }
    }
}

private struct LoadingCard: View {
    var body: some View {
        HStack(spacing: 12) {
            ProgressView()
                .tint(AppTheme.accent)
            Text("Syncing GitHub notifications…")
                .font(AppTheme.bodyFont)
                .foregroundStyle(AppTheme.textSecondary)
        }
        .panelBackground()
    }
}

private struct ErrorCard: View {
    let message: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(AttentionKind.failingChecks.accentColor)
            Text(message)
                .font(AppTheme.bodyFont)
                .foregroundStyle(AppTheme.textSecondary)
                .lineLimit(3)
        }
        .panelBackground()
    }
}
