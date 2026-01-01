import Foundation

struct CopilotSeatAssignment: Decodable, Hashable {
    let assignee: CopilotSeatAssignee?
    let assigneeType: String?
    let planType: String?
    let createdAt: Date?
    let lastActivityAt: Date?
    let lastActivityEditor: String?
    let pendingCancellationDate: Date?
    let updatedAt: Date?

    private enum CodingKeys: String, CodingKey {
        case assignee
        case assigneeType = "assignee_type"
        case planType = "plan_type"
        case createdAt = "created_at"
        case lastActivityAt = "last_activity_at"
        case lastActivityEditor = "last_activity_editor"
        case pendingCancellationDate = "pending_cancellation_date"
        case updatedAt = "updated_at"
    }
}

struct CopilotSeatAssignee: Decodable, Hashable {
    let login: String
    let avatarUrl: String?
    let htmlUrl: String?

    private enum CodingKeys: String, CodingKey {
        case login
        case avatarUrl = "avatar_url"
        case htmlUrl = "html_url"
    }
}
