import Foundation

enum AttentionKind: String, CaseIterable, Identifiable {
    case reviewRequested = "Review Requested"
    case mention = "Mention"
    case failingChecks = "Failing Checks"
    case stale = "Stale"
    case other = "Other"

    var id: String { rawValue }
}

enum AttentionProvider: String, CaseIterable, Identifiable {
    case github

    var id: String { rawValue }
}

struct AttentionItem: Identifiable, Hashable {
    let id: UUID
    let title: String
    let repo: String
    let kind: AttentionKind
    let provider: AttentionProvider
    let updatedAt: Date
    let threadId: String
    let subjectUrl: URL?
    let subjectType: String
    let repositoryUrl: URL
    let creator: AttentionCreator?

    init(
        id: UUID = UUID(),
        title: String,
        repo: String,
        kind: AttentionKind,
        provider: AttentionProvider,
        updatedAt: Date,
        threadId: String,
        subjectUrl: URL? = nil,
        subjectType: String = "Unknown",
        repositoryUrl: URL,
        creator: AttentionCreator? = nil
    ) {
        self.id = id
        self.title = title
        self.repo = repo
        self.kind = kind
        self.provider = provider
        self.updatedAt = updatedAt
        self.threadId = threadId
        self.subjectUrl = subjectUrl
        self.subjectType = subjectType
        self.repositoryUrl = repositoryUrl
        self.creator = creator
    }
}

struct AttentionCreator: Hashable {
    let login: String
    let avatarUrl: URL?
}

extension AttentionItem {
    func withCreator(_ creator: AttentionCreator?) -> AttentionItem {
        AttentionItem(
            id: id,
            title: title,
            repo: repo,
            kind: kind,
            provider: provider,
            updatedAt: updatedAt,
            threadId: threadId,
            subjectUrl: subjectUrl,
            subjectType: subjectType,
            repositoryUrl: repositoryUrl,
            creator: creator ?? self.creator
        )
    }
}
