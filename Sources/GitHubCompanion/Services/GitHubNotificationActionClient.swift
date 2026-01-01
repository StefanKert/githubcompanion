import Foundation

enum GitHubNotificationActionError: Error {
    case notAuthenticated(String)
    case notAvailable(String)
    case invalidResponse(String)
}

struct GitHubNotificationActionClient {
    private let cli = GitHubCLI()

    func markThreadRead(_ threadId: String) async throws {
        let output = try await cli.run(
            arguments: ["api", "-X", "PATCH", "/notifications/threads/\(threadId)", "--hostname", "github.com"]
        )
        if output.status != 0 {
            throw actionError(from: output.output)
        }
    }

    func muteThread(_ threadId: String) async throws {
        let output = try await cli.run(
            arguments: [
                "api",
                "-X",
                "PUT",
                "/notifications/threads/\(threadId)/subscription",
                "--hostname",
                "github.com",
                "-f",
                "ignored=true"
            ]
        )
        if output.status != 0 {
            throw actionError(from: output.output)
        }
    }

    func resolveSubjectHtmlUrl(_ url: URL) async throws -> URL? {
        let output = try await cli.run(arguments: ["api", url.absoluteString, "--hostname", "github.com"])
        if output.status != 0 {
            throw actionError(from: output.output)
        }
        guard let data = output.output.data(using: .utf8) else {
            throw GitHubNotificationActionError.invalidResponse(output.output)
        }
        let decoder = JSONDecoder()
        let response = try decoder.decode(GitHubNotificationHtmlResponse.self, from: data)
        return response.htmlUrl
    }

    func fetchSubjectCreator(_ url: URL) async throws -> AttentionCreator? {
        let output = try await cli.run(arguments: ["api", url.absoluteString, "--hostname", "github.com"])
        if output.status != 0 {
            throw actionError(from: output.output)
        }
        guard let data = output.output.data(using: .utf8) else {
            throw GitHubNotificationActionError.invalidResponse(output.output)
        }
        let decoder = JSONDecoder()
        let response = try decoder.decode(GitHubNotificationCreatorResponse.self, from: data)
        let actor = response.user ?? response.author ?? response.actor
        return actor.map { AttentionCreator(login: $0.login, avatarUrl: $0.avatarUrl) }
    }

    private func actionError(from output: String) -> GitHubNotificationActionError {
        let needsAuth = output.localizedCaseInsensitiveContains("authentication")
            || output.localizedCaseInsensitiveContains("not logged")
            || output.localizedCaseInsensitiveContains("login")
        if needsAuth {
            return .notAuthenticated(output)
        }
        let notFound = output.localizedCaseInsensitiveContains("not found")
            || output.localizedCaseInsensitiveContains("resource not accessible")
        if notFound {
            return .notAvailable(output)
        }
        return .invalidResponse(output)
    }
}

private struct GitHubNotificationHtmlResponse: Decodable {
    let htmlUrl: URL?

    private enum CodingKeys: String, CodingKey {
        case htmlUrl = "html_url"
    }
}

private struct GitHubNotificationCreatorResponse: Decodable {
    let user: GitHubNotificationActor?
    let author: GitHubNotificationActor?
    let actor: GitHubNotificationActor?
}

private struct GitHubNotificationActor: Decodable {
    let login: String
    let avatarUrl: URL?

    private enum CodingKeys: String, CodingKey {
        case login
        case avatarUrl = "avatar_url"
    }
}
