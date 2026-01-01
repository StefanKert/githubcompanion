import Foundation

struct CopilotMetricsDay: Decodable {
    let date: Date
    let totalActiveUsers: Int?
    let totalEngagedUsers: Int?
    let copilotIdeCodeCompletions: CopilotMetricsCodeCompletions?

    private enum CodingKeys: String, CodingKey {
        case date
        case totalActiveUsers = "total_active_users"
        case totalEngagedUsers = "total_engaged_users"
        case copilotIdeCodeCompletions = "copilot_ide_code_completions"
    }
}

struct CopilotMetricsCodeCompletions: Decodable {
    let editors: [CopilotMetricsEditor]?
}

struct CopilotMetricsEditor: Decodable {
    let models: [CopilotMetricsModel]?
}

struct CopilotMetricsModel: Decodable {
    let languages: [CopilotMetricsLanguage]?
}

struct CopilotMetricsLanguage: Decodable {
    let totalCodeAcceptances: Int?
    let totalCodeSuggestions: Int?
    let totalCodeLinesAccepted: Int?
    let totalCodeLinesSuggested: Int?

    private enum CodingKeys: String, CodingKey {
        case totalCodeAcceptances = "total_code_acceptances"
        case totalCodeSuggestions = "total_code_suggestions"
        case totalCodeLinesAccepted = "total_code_lines_accepted"
        case totalCodeLinesSuggested = "total_code_lines_suggested"
    }
}

struct CopilotUsageResponse: Decodable {
    let totalSeats: Int?
    let totalActiveUsers: Int?
    let totalEngagedUsers: Int?
    let usageBreakdown: [CopilotUsageResponseDay]

    private enum CodingKeys: String, CodingKey {
        case totalSeats = "total_seats"
        case totalActiveUsers = "total_active_users"
        case totalEngagedUsers = "total_engaged_users"
        case usageBreakdown = "usage_breakdown"
    }
}

struct CopilotUsageResponseDay: Decodable {
    let day: Date
    let totalSuggestionsCount: Int?
    let totalAcceptancesCount: Int?
    let totalLinesSuggested: Int?
    let totalLinesAccepted: Int?
    let totalActiveUsers: Int?
    let totalEngagedUsers: Int?

    private enum CodingKeys: String, CodingKey {
        case day
        case totalSuggestionsCount = "total_suggestions_count"
        case totalAcceptancesCount = "total_acceptances_count"
        case totalLinesSuggested = "total_lines_suggested"
        case totalLinesAccepted = "total_lines_accepted"
        case totalActiveUsers = "total_active_users"
        case totalEngagedUsers = "total_engaged_users"
    }
}

struct CopilotMetricsTotals {
    var totalSuggestions = 0
    var totalAcceptances = 0
    var totalLinesSuggested = 0
    var totalLinesAccepted = 0
}
