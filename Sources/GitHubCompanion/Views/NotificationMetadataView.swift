import SwiftUI

struct MetadataSeparator: View {
    var body: some View {
        Text("•")
            .foregroundStyle(AppTheme.textSecondary)
    }
}

struct NotificationTypeBadge: View {
    let type: String

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: iconName)
            Text(displayName)
                .lineLimit(1)
        }
    }

    private var displayName: String {
        switch type {
        case "PullRequest":
            "Pull Request"
        case "CheckSuite":
            "Check Suite"
        case "CheckRun":
            "Check Run"
        case "RepositoryInvitation":
            "Repo Invite"
        default:
            type.isEmpty ? "Notification" : type
        }
    }

    private var iconName: String {
        switch type {
        case "PullRequest":
            "arrow.triangle.branch"
        case "Issue":
            "exclamationmark.circle"
        case "Discussion":
            "text.bubble"
        case "Release":
            "tag"
        case "Commit":
            "chevron.left.slash.chevron.right"
        case "CheckSuite", "CheckRun":
            "checkmark.seal"
        case "RepositoryInvitation":
            "person.crop.circle.badge.plus"
        default:
            "bell"
        }
    }
}

struct CreatorBadge: View {
    let creator: AttentionCreator?

    var body: some View {
        HStack(spacing: 6) {
            if let avatarUrl = creator?.avatarUrl {
                AsyncImage(url: avatarUrl) { image in
                    image
                        .resizable()
                        .scaledToFill()
                } placeholder: {
                    Circle()
                        .fill(Color.white.opacity(0.12))
                }
                .frame(width: 16, height: 16)
                .clipShape(Circle())
            } else {
                Image(systemName: "person.crop.circle")
            }
            Text(creator.map { "@\($0.login)" } ?? "Unknown author")
                .lineLimit(1)
        }
    }
}
