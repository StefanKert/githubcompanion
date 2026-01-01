import Foundation

struct FocusRepoStats: Hashable {
    let repo: String
    let total: Int
    let failingChecks: Int
    let reviewRequested: Int
    let mentions: Int
    let other: Int
    let lastUpdated: Date?
}

struct ReportScope: Hashable, Codable {
    var organization: String?
    var isPinned: Bool
    var updatedAt: Date

    init(
        organization: String? = nil,
        isPinned: Bool = false,
        updatedAt: Date = Date()
    ) {
        self.organization = organization
        self.isPinned = isPinned
        self.updatedAt = updatedAt
    }

    var displayName: String {
        if let organization, !organization.isEmpty {
            return organization
        }
        return "All Orgs"
    }
}

enum CopilotTimeRange: String, CaseIterable, Identifiable {
    case last7Days
    case last30Days
    case last90Days

    var id: String { rawValue }

    var label: String {
        switch self {
        case .last7Days:
            "7D"
        case .last30Days:
            "30D"
        case .last90Days:
            "90D"
        }
    }

    var days: Int {
        switch self {
        case .last7Days:
            7
        case .last30Days:
            30
        case .last90Days:
            90
        }
    }
}

enum CopilotAccessState: Hashable {
    case loading
    case available
    case noAccess
    case notAuthenticated
    case error(String)
}
