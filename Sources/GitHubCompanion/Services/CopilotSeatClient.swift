import Foundation

enum CopilotSeatError: Error {
    case notAvailable(String)
    case notAuthenticated(String)
    case invalidResponse(String)
}

struct CopilotSeatClient {
    private let cli = GitHubCLI()
    private let copilotHeaders = [
        "-H",
        "X-GitHub-Api-Version: 2022-11-28",
        "-H",
        "Accept: application/vnd.github+json"
    ]

    func fetchSeats(org: String) async throws -> [CopilotSeatAssignment] {
        let output = try await cli.run(
            arguments: [
                "api",
                "/orgs/\(org)/copilot/billing/seats",
                "--paginate",
                "--hostname",
                "github.com"
            ] + copilotHeaders
        )
        if output.status != 0 {
            let accessDenied = output.output.localizedCaseInsensitiveContains("resource not accessible")
                || output.output.localizedCaseInsensitiveContains("not found")
                || output.output.localizedCaseInsensitiveContains("copilot")
            if accessDenied {
                throw CopilotSeatError.notAvailable(output.output)
            }
            let needsAuth = output.output.localizedCaseInsensitiveContains("authentication")
                || output.output.localizedCaseInsensitiveContains("not logged")
            if needsAuth {
                throw CopilotSeatError.notAuthenticated(output.output)
            }
            throw CopilotSeatError.invalidResponse(output.output)
        }

        guard let data = output.output.data(using: .utf8) else {
            throw CopilotSeatError.invalidResponse("Copilot seat data invalid.")
        }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return try decoder.decode([CopilotSeatAssignment].self, from: data)
    }
}
