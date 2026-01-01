import Foundation

struct CopilotUsage: Hashable {
    let org: String
    let totalSeats: Int?
    let totalActiveUsers: Int?
    let totalEngagedUsers: Int?
    let days: [CopilotUsageDay]
}

struct CopilotUsageDay: Hashable {
    let day: Date
    let totalSuggestions: Int
    let totalAcceptances: Int
    let totalLinesSuggested: Int
    let totalLinesAccepted: Int
    let totalActiveUsers: Int?
    let totalEngagedUsers: Int?
}

struct CopilotUsageMetrics: Hashable {
    let totalSuggestions: Int
    let totalAcceptances: Int
    let totalLinesSuggested: Int
    let totalLinesAccepted: Int
    let acceptanceRate: Double
    let activeSeatPercent: Double?
    let engagedSeatPercent: Double?
}

struct CopilotUsageTrendPoint: Hashable {
    let day: Date
    let acceptanceRate: Double
    let activeSeatPercent: Double?
    let engagedSeatPercent: Double?
}

struct CopilotUsageInsight: Hashable {
    enum Severity: String, Hashable {
        case info
        case warning
    }

    let severity: Severity
    let title: String
    let detail: String
}

enum CopilotUsageError: Error {
    case notAvailable(String)
    case notAuthenticated(String)
    case invalidResponse(String)
}

struct CopilotUsageClient {
    private let cli = GitHubCLI()
    private let copilotHeaders = [
        "-H",
        "X-GitHub-Api-Version: 2022-11-28",
        "-H",
        "Accept: application/vnd.github+json"
    ]

    func fetchUsage(preferredOrg: String?) async throws -> CopilotUsage? {
        var logs: [String] = []
        let orgs = try await fetchOrganizations(logs: &logs)
        if let preferredOrg, !preferredOrg.isEmpty {
            if let matchingOrg = orgs.first(where: { $0.login == preferredOrg }) {
                if let usage = try await fetchUsage(for: matchingOrg, logs: &logs) {
                    return usage
                }
            }
        }
        for org in orgs {
            if let usage = try await fetchUsage(for: org, logs: &logs) {
                return usage
            }
        }
        let message = logs.isEmpty ? "No accessible Copilot usage endpoints." : logs.joined(separator: "\n")
        throw CopilotUsageError.notAvailable(message)
    }

    private func fetchOrganizations(logs _: inout [String]) async throws -> [GitHubOrg] {
        let orgsOutput = try await cli.run(arguments: ["api", "/user/orgs", "--paginate", "--hostname", "github.com"])
        if orgsOutput.status != 0 {
            let needsAuth = orgsOutput.output.localizedCaseInsensitiveContains("authentication")
                || orgsOutput.output.localizedCaseInsensitiveContains("not logged")
                || orgsOutput.output.localizedCaseInsensitiveContains("login")
            if needsAuth {
                let message = "Copilot org list failed: \(orgsOutput.output)"
                throw CopilotUsageError.notAuthenticated(message)
            }
            let message = "Copilot org list failed: \(orgsOutput.output)"
            throw CopilotUsageError.invalidResponse(message)
        }

        guard let orgData = orgsOutput.output.data(using: .utf8) else {
            throw CopilotUsageError.invalidResponse("Copilot org list: invalid data.")
        }
        let decoder = JSONDecoder()
        return (try? decoder.decode([GitHubOrg].self, from: orgData)) ?? []
    }

    private func fetchUsage(for org: GitHubOrg, logs: inout [String]) async throws -> CopilotUsage? {
        let endpoints = [
            "/orgs/\(org.login)/copilot/metrics",
            "/orgs/\(org.login)/copilot/usage"
        ]
        for endpoint in endpoints {
            let usageOutput = try await cli.run(
                arguments: ["api", endpoint, "--hostname", "github.com"] + copilotHeaders
            )
            if usageOutput.status != 0 {
                let accessDenied = usageOutput.output.localizedCaseInsensitiveContains("resource not accessible")
                    || usageOutput.output.localizedCaseInsensitiveContains("not found")
                    || usageOutput.output.localizedCaseInsensitiveContains("copilot")
                if accessDenied {
                    logs.append("Copilot usage denied for \(org.login) at \(endpoint).")
                    continue
                }
                let needsAuth = usageOutput.output.localizedCaseInsensitiveContains("authentication")
                    || usageOutput.output.localizedCaseInsensitiveContains("not logged")
                if needsAuth {
                    let message = "Copilot usage auth failed for \(org.login): \(usageOutput.output)"
                    throw CopilotUsageError.notAuthenticated(message)
                }
                logs.append("Copilot usage error for \(org.login) at \(endpoint): \(usageOutput.output)")
                continue
            }

            guard let usageData = usageOutput.output.data(using: .utf8) else {
                logs.append("Copilot usage data invalid for \(org.login) at \(endpoint).")
                continue
            }
            if let response = try? decodeMetricsResponse(from: usageData) {
                return usage(from: response, org: org.login)
            }
            if let response = try? decodeUsageResponse(from: usageData) {
                return usage(from: response, org: org.login)
            }
            logs.append("Copilot usage decode failed for \(org.login) at \(endpoint).")
        }
        return nil
    }

    private func decodeMetricsResponse(from data: Data) throws -> [CopilotMetricsDay] {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .formatted(CopilotUsageDay.dateFormatter)
        return try decoder.decode([CopilotMetricsDay].self, from: data)
    }

    private func decodeUsageResponse(from data: Data) throws -> CopilotUsageResponse {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .formatted(CopilotUsageDay.dateFormatter)
        return try decoder.decode(CopilotUsageResponse.self, from: data)
    }

    private func usage(from response: [CopilotMetricsDay], org: String) -> CopilotUsage {
        let days = response
            .map { day in
                let totals = totals(from: day)
                return CopilotUsageDay(
                    day: day.date,
                    totalSuggestions: totals.totalSuggestions,
                    totalAcceptances: totals.totalAcceptances,
                    totalLinesSuggested: totals.totalLinesSuggested,
                    totalLinesAccepted: totals.totalLinesAccepted,
                    totalActiveUsers: day.totalActiveUsers,
                    totalEngagedUsers: day.totalEngagedUsers
                )
            }
            .sorted { $0.day < $1.day }
        let latest = days.last
        return CopilotUsage(
            org: org,
            totalSeats: nil,
            totalActiveUsers: latest?.totalActiveUsers,
            totalEngagedUsers: latest?.totalEngagedUsers,
            days: days
        )
    }

    private func usage(from response: CopilotUsageResponse, org: String) -> CopilotUsage {
        let days = response.usageBreakdown
            .map {
                CopilotUsageDay(
                    day: $0.day,
                    totalSuggestions: $0.totalSuggestionsCount ?? 0,
                    totalAcceptances: $0.totalAcceptancesCount ?? 0,
                    totalLinesSuggested: $0.totalLinesSuggested ?? 0,
                    totalLinesAccepted: $0.totalLinesAccepted ?? 0,
                    totalActiveUsers: $0.totalActiveUsers,
                    totalEngagedUsers: $0.totalEngagedUsers
                )
            }
            .sorted { $0.day < $1.day }
        return CopilotUsage(
            org: org,
            totalSeats: response.totalSeats,
            totalActiveUsers: response.totalActiveUsers,
            totalEngagedUsers: response.totalEngagedUsers,
            days: days
        )
    }

    private func totals(from day: CopilotMetricsDay) -> CopilotMetricsTotals {
        let languages = day.copilotIdeCodeCompletions?.editors?
            .flatMap { $0.models ?? [] }
            .flatMap { $0.languages ?? [] } ?? []
        let totals = languages.reduce(into: CopilotMetricsTotals()) { partial, language in
            partial.totalSuggestions += language.totalCodeSuggestions ?? 0
            partial.totalAcceptances += language.totalCodeAcceptances ?? 0
            partial.totalLinesSuggested += language.totalCodeLinesSuggested ?? 0
            partial.totalLinesAccepted += language.totalCodeLinesAccepted ?? 0
        }
        return totals
    }
}

extension CopilotUsage {
    func metrics(for days: [CopilotUsageDay]) -> CopilotUsageMetrics {
        let totalSuggestions = days.reduce(0) { $0 + $1.totalSuggestions }
        let totalAcceptances = days.reduce(0) { $0 + $1.totalAcceptances }
        let totalLinesSuggested = days.reduce(0) { $0 + $1.totalLinesSuggested }
        let totalLinesAccepted = days.reduce(0) { $0 + $1.totalLinesAccepted }
        let acceptanceRate = totalSuggestions > 0 ? Double(totalAcceptances) / Double(totalSuggestions) : 0
        let activeSeatPercent: Double? = totalSeats.flatMap { seats in
            guard seats > 0 else { return nil }
            let active = totalActiveUsers ?? 0
            return Double(active) / Double(seats)
        }
        let engagedSeatPercent: Double? = totalSeats.flatMap { seats in
            guard seats > 0 else { return nil }
            let engaged = totalEngagedUsers ?? 0
            return Double(engaged) / Double(seats)
        }
        return CopilotUsageMetrics(
            totalSuggestions: totalSuggestions,
            totalAcceptances: totalAcceptances,
            totalLinesSuggested: totalLinesSuggested,
            totalLinesAccepted: totalLinesAccepted,
            acceptanceRate: acceptanceRate,
            activeSeatPercent: activeSeatPercent,
            engagedSeatPercent: engagedSeatPercent
        )
    }

    func trend(for days: [CopilotUsageDay]) -> [CopilotUsageTrendPoint] {
        days.map { day in
            let acceptanceRate = day.totalSuggestions > 0
                ? Double(day.totalAcceptances) / Double(day.totalSuggestions)
                : 0
            let activeSeatPercent: Double? = totalSeats.flatMap { seats in
                guard seats > 0 else { return nil }
                let active = day.totalActiveUsers ?? totalActiveUsers ?? 0
                return Double(active) / Double(seats)
            }
            let engagedSeatPercent: Double? = totalSeats.flatMap { seats in
                guard seats > 0 else { return nil }
                let engaged = day.totalEngagedUsers ?? totalEngagedUsers ?? 0
                return Double(engaged) / Double(seats)
            }
            return CopilotUsageTrendPoint(
                day: day.day,
                acceptanceRate: acceptanceRate,
                activeSeatPercent: activeSeatPercent,
                engagedSeatPercent: engagedSeatPercent
            )
        }
    }

    func insights(for days: [CopilotUsageDay]) -> [CopilotUsageInsight] {
        guard days.count > 6 else { return [] }
        let midIndex = max(days.count / 2, 1)
        let firstHalf = Array(days.prefix(midIndex))
        let secondHalf = Array(days.suffix(from: midIndex))

        let firstMetrics = metrics(for: firstHalf)
        let secondMetrics = metrics(for: secondHalf)

        var insights: [CopilotUsageInsight] = []
        let acceptanceDelta = secondMetrics.acceptanceRate - firstMetrics.acceptanceRate
        if acceptanceDelta <= -0.08 {
            insights.append(
                CopilotUsageInsight(
                    severity: .warning,
                    title: "Acceptance rate dropped",
                    detail: "Down \(abs(acceptanceDelta).formatted(.percent)) vs earlier period."
                )
            )
        } else if acceptanceDelta >= 0.08 {
            insights.append(
                CopilotUsageInsight(
                    severity: .info,
                    title: "Acceptance rate improved",
                    detail: "Up \(acceptanceDelta.formatted(.percent)) vs earlier period."
                )
            )
        }

        if let engagedPercent = secondMetrics.engagedSeatPercent, engagedPercent < 0.2 {
            insights.append(
                CopilotUsageInsight(
                    severity: .warning,
                    title: "Low engaged seats",
                    detail: "Engaged usage below \(0.2.formatted(.percent))."
                )
            )
        }

        if insights.isEmpty {
            insights.append(
                CopilotUsageInsight(
                    severity: .info,
                    title: "Usage stable",
                    detail: "No major changes detected in the selected period."
                )
            )
        }

        return insights
    }
}

private struct GitHubOrg: Decodable {
    let login: String
}

extension CopilotUsageDay {
    static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()
}
