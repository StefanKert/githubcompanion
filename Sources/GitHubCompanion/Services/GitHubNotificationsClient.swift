import Foundation

struct GitHubNotification: Decodable, Hashable {
    let id: String
    let reason: String
    let subject: GitHubNotificationSubject
    let repository: GitHubNotificationRepository
    let updatedAt: Date

    private enum CodingKeys: String, CodingKey {
        case id
        case reason
        case subject
        case repository
        case updatedAt = "updated_at"
    }
}

struct GitHubNotificationSubject: Decodable, Hashable {
    let title: String
    let type: String
    let url: URL?
}

struct GitHubNotificationRepository: Decodable, Hashable {
    let fullName: String
    let htmlUrl: URL

    private enum CodingKeys: String, CodingKey {
        case fullName = "full_name"
        case htmlUrl = "html_url"
    }
}

enum GitHubClientError: Error, LocalizedError {
    case cliUnavailable
    case invalidResponse
    case notAuthenticated

    var errorDescription: String? {
        switch self {
        case .cliUnavailable:
            "GitHub CLI (gh) is not available. Install it or set GH_PATH."
        case .invalidResponse:
            "Unable to decode GitHub notifications."
        case .notAuthenticated:
            "GitHub CLI is not authenticated. Run: gh auth login"
        }
    }
}

struct GitHubNotificationsClient {
    private let cli = GitHubCLI()

    func fetchNotifications() async throws -> [GitHubNotification] {
        let output = try await cli.run(arguments: ["api", "/notifications", "--hostname", "github.com"])
        if output.status != 0 {
            let needsAuth = output.output.localizedCaseInsensitiveContains("authentication")
                || output.output.localizedCaseInsensitiveContains("not logged")
                || output.output.localizedCaseInsensitiveContains("login")
            if needsAuth {
                throw GitHubClientError.notAuthenticated
            }
            throw GitHubClientError.invalidResponse
        }

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        guard let data = output.output.data(using: .utf8) else {
            throw GitHubClientError.invalidResponse
        }
        do {
            return try decoder.decode([GitHubNotification].self, from: data)
        } catch {
            throw GitHubClientError.invalidResponse
        }
    }
}

struct GitHubCLI {
    func run(arguments: [String]) async throws -> (status: Int32, output: String) {
        guard let ghURL = resolveGitHubCLI() else {
            throw GitHubClientError.cliUnavailable
        }

        let process = Process()
        process.executableURL = ghURL
        process.arguments = arguments

        let stdout = Pipe()
        process.standardOutput = stdout
        process.standardError = stdout

        try process.run()

        let data = stdout.fileHandleForReading.readDataToEndOfFile()
        process.waitUntilExit()
        guard let output = String(data: data, encoding: .utf8) else {
            throw GitHubClientError.invalidResponse
        }
        return (process.terminationStatus, output)
    }

    private func resolveGitHubCLI() -> URL? {
        let environment = ProcessInfo.processInfo.environment
        if let customPath = environment["GH_PATH"], !customPath.isEmpty {
            let url = URL(fileURLWithPath: customPath)
            if FileManager.default.isExecutableFile(atPath: url.path) {
                return url
            }
        }

        let candidatePaths = [
            "/opt/homebrew/bin/gh",
            "/usr/local/bin/gh",
            "/usr/bin/gh"
        ]

        for path in candidatePaths where FileManager.default.isExecutableFile(atPath: path) {
            return URL(fileURLWithPath: path)
        }

        return nil
    }
}

extension AttentionKind {
    init(reason: String) {
        switch reason {
        case "review_requested", "review_request_removed":
            self = .reviewRequested
        case "mention", "team_mention", "assigned":
            self = .mention
        case "ci_activity":
            self = .failingChecks
        case "security_alert", "dependency_alert":
            self = .failingChecks
        default:
            self = .other
        }
    }
}
