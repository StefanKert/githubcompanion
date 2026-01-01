import Foundation

struct GitHubOrganization: Decodable, Hashable {
    let login: String
    let name: String?
}

struct GitHubScopeClient {
    private let cli = GitHubCLI()

    func fetchOrganizations() async throws -> [GitHubOrganization] {
        let output = try await cli.run(arguments: ["api", "/user/orgs", "--paginate", "--hostname", "github.com"])
        guard output.status == 0, let data = output.output.data(using: .utf8) else {
            throw GitHubClientError.invalidResponse
        }
        return (try? JSONDecoder().decode([GitHubOrganization].self, from: data)) ?? []
    }
}
