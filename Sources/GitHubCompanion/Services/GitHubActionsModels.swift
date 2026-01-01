import Foundation

struct GitHubActionsRunsResponse: Decodable {
    let workflowRuns: [GitHubActionsRun]

    private enum CodingKeys: String, CodingKey {
        case workflowRuns = "workflow_runs"
    }
}

struct GitHubActionsRun: Decodable, Hashable {
    let id: Int
    let name: String?
    let status: String
    let conclusion: String?
    let htmlUrl: URL
    let headBranch: String?
    let event: String?
    let runNumber: Int?
    let createdAt: Date?
    let updatedAt: Date?
    let actor: GitHubActionsActor?

    private enum CodingKeys: String, CodingKey {
        case id
        case name
        case status
        case conclusion
        case htmlUrl = "html_url"
        case headBranch = "head_branch"
        case event
        case runNumber = "run_number"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
        case actor
    }
}

struct GitHubActionsActor: Decodable, Hashable {
    let login: String?
    let avatarUrl: String?

    private enum CodingKeys: String, CodingKey {
        case login
        case avatarUrl = "avatar_url"
    }
}
