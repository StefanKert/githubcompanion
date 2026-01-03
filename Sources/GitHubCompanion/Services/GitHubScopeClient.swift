import Foundation

struct GitHubOrganization: Decodable, Hashable {
    let login: String
    let name: String?
}

struct GitHubScopeClient {
    private let cli = GitHubCLI()

    func fetchOrganizations() async throws -> [GitHubOrganization] {
        let output = try await cli.run(arguments: ["api", "/user/orgs", "--paginate", "--hostname", "github.com"])
        guard output.status == 0 else {
            let trimmedOutput = output.output.trimmingCharacters(in: .whitespacesAndNewlines)
            let details = "GitHub CLI failed (status \(output.status)). \(trimmedOutput)"
            throw GitHubClientError.invalidResponse(details: details)
        }
        guard let data = output.output.data(using: .utf8) else {
            throw GitHubClientError.invalidResponse(details: "GitHub CLI output was not valid UTF-8.")
        }
        do {
            return try JSONDecoder().decode([GitHubOrganization].self, from: data)
        } catch {
            throw GitHubClientError.invalidResponse(details: "Decode error: \(error.localizedDescription)")
        }
    }
}
