import Foundation

struct GitHubIssueSearchResponse: Decodable {
    let totalCount: Int

    private enum CodingKeys: String, CodingKey {
        case totalCount = "total_count"
    }
}

enum GitHubIssuesError: Error, LocalizedError {
    case cliUnavailable
    case invalidResponse
    case notAuthenticated

    var errorDescription: String? {
        switch self {
        case .cliUnavailable:
            "GitHub CLI (gh) is not available. Install it or set GH_PATH."
        case .invalidResponse:
            "Unable to load GitHub issues."
        case .notAuthenticated:
            "GitHub CLI is not authenticated. Run: gh auth login"
        }
    }
}

struct GitHubIssuesClient {
    private let cli = GitHubCLI()

    func fetchAssignedIssueCount(org: String) async throws -> Int {
        let query = ["assignee:@me", "is:issue", "state:open", "org:\(org)"].joined(separator: "+")
        return try await fetchCount(query: query)
    }

    func fetchOpenIssueCount(org: String) async throws -> Int {
        let query = ["is:issue", "state:open", "org:\(org)"].joined(separator: "+")
        return try await fetchCount(query: query)
    }

    private func fetchCount(query: String) async throws -> Int {
        let output = try await cli.run(arguments: [
            "api",
            "/search/issues",
            "-f",
            "q=\(query)",
            "--hostname",
            "github.com"
        ])
        if output.status != 0 {
            let needsAuth = output.output.localizedCaseInsensitiveContains("authentication")
                || output.output.localizedCaseInsensitiveContains("not logged")
                || output.output.localizedCaseInsensitiveContains("login")
            if needsAuth {
                throw GitHubIssuesError.notAuthenticated
            }
            throw GitHubIssuesError.invalidResponse
        }

        let decoder = JSONDecoder()
        guard let data = output.output.data(using: .utf8) else {
            throw GitHubIssuesError.invalidResponse
        }
        do {
            let response = try decoder.decode(GitHubIssueSearchResponse.self, from: data)
            return response.totalCount
        } catch {
            throw GitHubIssuesError.invalidResponse
        }
    }
}
