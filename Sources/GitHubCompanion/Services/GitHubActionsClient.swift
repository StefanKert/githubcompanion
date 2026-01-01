import Foundation

enum GitHubActionsError: Error {
    case notAuthenticated(String)
    case notAvailable(String)
    case invalidResponse(String)
}

actor GitHubActionsCache {
    struct Entry {
        let fetchedAt: Date
        let runs: [GitHubActionsRun]
    }

    private var entries: [String: Entry] = [:]

    func cachedRuns(for repo: String, ttl: TimeInterval) -> [GitHubActionsRun]? {
        guard let entry = entries[repo] else { return nil }
        if Date().timeIntervalSince(entry.fetchedAt) <= ttl {
            return entry.runs
        }
        return nil
    }

    func storeRuns(_ runs: [GitHubActionsRun], for repo: String) {
        entries[repo] = Entry(fetchedAt: Date(), runs: runs)
    }
}

struct GitHubActionsClient {
    private let cli = GitHubCLI()
    private let cache = GitHubActionsCache()
    private let cacheTTL: TimeInterval = 120

    func fetchRuns(for repoFullName: String, forceRefresh: Bool = false) async throws -> [GitHubActionsRun] {
        if !forceRefresh, let cached = await cache.cachedRuns(for: repoFullName, ttl: cacheTTL) {
            return cached
        }

        let output = try await cli.run(arguments: [
            "api",
            "/repos/\(repoFullName)/actions/runs",
            "--hostname",
            "github.com",
            "-f",
            "per_page=20"
        ])
        if output.status != 0 {
            throw actionError(from: output.output)
        }

        guard let data = output.output.data(using: .utf8) else {
            throw GitHubActionsError.invalidResponse("Actions run data invalid.")
        }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let response = try decoder.decode(GitHubActionsRunsResponse.self, from: data)
        await cache.storeRuns(response.workflowRuns, for: repoFullName)
        return response.workflowRuns
    }

    private func actionError(from output: String) -> GitHubActionsError {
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
