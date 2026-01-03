import Foundation

struct GitHubGraphQLError: Decodable {
    let message: String
}

struct GitHubGraphQLSearchResult: Decodable {
    let issueCount: Int
}

struct GitHubGraphQLSearchData: Decodable {
    let search: GitHubGraphQLSearchResult
}

struct GitHubGraphQLSearchResponse: Decodable {
    let data: GitHubGraphQLSearchData?
    let errors: [GitHubGraphQLError]?
}

struct GitHubViewer: Decodable {
    let login: String
}

enum GitHubIssuesError: Error, LocalizedError {
    case cliUnavailable
    case invalidResponse(details: String)
    case notAuthenticated

    var errorDescription: String? {
        switch self {
        case .cliUnavailable:
            "GitHub CLI (gh) is not available. Install it or set GH_PATH."
        case let .invalidResponse(details):
            "Unable to load GitHub issues. \(details)"
        case .notAuthenticated:
            "GitHub CLI is not authenticated. Run: gh auth login"
        }
    }
}

struct GitHubIssuesClient {
    private let cli = GitHubCLI()

    func fetchAssignedIssueCount(org: String) async throws -> Int {
        let login = try await fetchViewerLogin()
        let query = ["assignee:\(login)", "is:issue", "state:open", "org:\(org)"].joined(separator: " ")
        return try await fetchSearchIssueCount(query: query)
    }

    func fetchOpenIssueCount(org: String) async throws -> Int {
        let query = ["is:issue", "state:open", "org:\(org)"].joined(separator: " ")
        return try await fetchSearchIssueCount(query: query)
    }

    private func fetchViewerLogin() async throws -> String {
        let output = try await cli.run(arguments: ["api", "/user", "--hostname", "github.com"])
        if output.status != 0 {
            let needsAuth = output.output.localizedCaseInsensitiveContains("authentication")
                || output.output.localizedCaseInsensitiveContains("not logged")
                || output.output.localizedCaseInsensitiveContains("login")
            if needsAuth {
                throw GitHubIssuesError.notAuthenticated
            }
            let trimmedOutput = output.output.trimmingCharacters(in: .whitespacesAndNewlines)
            let details = "GitHub CLI failed (status \(output.status)). \(trimmedOutput)"
            throw GitHubIssuesError.invalidResponse(details: details)
        }

        guard let data = output.output.data(using: .utf8) else {
            throw GitHubIssuesError.invalidResponse(details: "GitHub CLI output was not valid UTF-8.")
        }
        do {
            let response = try JSONDecoder().decode(GitHubViewer.self, from: data)
            return response.login
        } catch {
            throw GitHubIssuesError.invalidResponse(details: "Decode error: \(error.localizedDescription)")
        }
    }

    private func fetchSearchIssueCount(query: String) async throws -> Int {
        let graphql = [
            "query($searchQuery: String!) {",
            "search(type: ISSUE, query: $searchQuery, first: 1) { issueCount }",
            "}"
        ].joined(separator: " ")
        let output = try await cli.run(arguments: [
            "api",
            "graphql",
            "-f",
            "query=\(graphql)",
            "-f",
            "searchQuery=\(query)",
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
            let trimmedOutput = output.output.trimmingCharacters(in: .whitespacesAndNewlines)
            let details = "GitHub CLI failed (status \(output.status)). \(trimmedOutput)"
            throw GitHubIssuesError.invalidResponse(details: details)
        }
        return try Self.parseSearchIssueCount(from: output.output)
    }

    static func parseSearchIssueCount(from output: String) throws -> Int {
        guard let data = output.data(using: .utf8) else {
            throw GitHubIssuesError.invalidResponse(details: "GitHub CLI output was not valid UTF-8.")
        }
        do {
            let response = try JSONDecoder().decode(GitHubGraphQLSearchResponse.self, from: data)
            if let errors = response.errors, !errors.isEmpty {
                let message = errors.map(\.message).joined(separator: " | ")
                throw GitHubIssuesError.invalidResponse(details: "GraphQL errors: \(message)")
            }
            guard let count = response.data?.search.issueCount else {
                throw GitHubIssuesError.invalidResponse(details: "GraphQL response missing issue count.")
            }
            return count
        } catch let error as GitHubIssuesError {
            throw error
        } catch {
            throw GitHubIssuesError.invalidResponse(details: "Decode error: \(error.localizedDescription)")
        }
    }
}
