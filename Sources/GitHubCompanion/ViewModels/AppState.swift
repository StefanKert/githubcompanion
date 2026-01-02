import Foundation
import Observation

@MainActor
@Observable
final class AppState {
    enum DefaultsKey {
        static let refreshIntervalMinutes = "refreshIntervalMinutes"
        static let notificationsEnabled = "notificationsEnabled"
        static let focusedRepo = "focusedRepo"
        static let reportScope = "reportScope"
        static let recentReportScopes = "recentReportScopes"
        static let copilotTimeRange = "copilotTimeRange"
        static let debugEnabled = "debugEnabled"
        static let actionsAlertsEnabled = "actionsAlertsEnabled"
    }

    var scopes: [Scope]
    var selectedScope: Scope
    var attentionItems: [AttentionItem]
    var lastRefresh: Date?
    var isLoading = false
    var lastError: String?
    var copilotUsage: CopilotUsage?
    var copilotSeatAssignments: [CopilotSeatAssignment] = []
    var copilotSeatIsLoading = false
    var copilotSeatLastError: String?
    var actionsRunsByRepo: [String: [GitHubActionsRun]] = [:]
    var actionsIsLoading = false
    var actionsLastError: String?
    var assignedIssuesCount: Int?
    var totalIssuesCount: Int?
    var issuesIsLoading = false
    var issuesLastError: String?
    var copilotAccessState: CopilotAccessState = .loading
    var toastMessage: String?
    var copilotTimeRange: CopilotTimeRange {
        didSet {
            UserDefaults.standard.set(copilotTimeRange.rawValue, forKey: DefaultsKey.copilotTimeRange)
        }
    }

    var debugEnabled: Bool {
        didSet {
            UserDefaults.standard.set(debugEnabled, forKey: DefaultsKey.debugEnabled)
            if debugEnabled {
                logDebug("Debug logging enabled.")
            }
        }
    }

    var debugMessages: [String] = []

    var reportScope: ReportScope {
        didSet {
            persistReportScope()
        }
    }

    var recentReportScopes: [ReportScope] {
        didSet {
            persistRecentReportScopes()
        }
    }

    var reportOrganizations: [GitHubOrganization] = []
    var focusedRepo: String {
        didSet {
            UserDefaults.standard.set(focusedRepo, forKey: DefaultsKey.focusedRepo)
        }
    }

    var refreshIntervalMinutes: Int {
        didSet {
            let clamped = min(max(refreshIntervalMinutes, 1), 60)
            if refreshIntervalMinutes != clamped {
                refreshIntervalMinutes = clamped
                return
            }
            UserDefaults.standard.set(refreshIntervalMinutes, forKey: DefaultsKey.refreshIntervalMinutes)
            restartAutoRefresh()
        }
    }

    var notificationsEnabled: Bool {
        didSet {
            UserDefaults.standard.set(notificationsEnabled, forKey: DefaultsKey.notificationsEnabled)
        }
    }

    var actionsAlertsEnabled: Bool {
        didSet {
            UserDefaults.standard.set(actionsAlertsEnabled, forKey: DefaultsKey.actionsAlertsEnabled)
        }
    }

    let client = GitHubNotificationsClient()
    let notificationActionClient = GitHubNotificationActionClient()
    let notifier = NotificationManager()
    let copilotClient = CopilotUsageClient()
    let copilotSeatClient = CopilotSeatClient()
    let actionsClient = GitHubActionsClient()
    let issuesClient = GitHubIssuesClient()
    let scopeClient = GitHubScopeClient()
    var scopeLastFetched: Date?
    var refreshTask: Task<Void, Never>?
    var lastNotifiedIds = Set<String>()
    var lastNotifiedActionIds = Set<Int>()
    var subjectActorCache: [URL: AttentionCreator] = [:]

    init() {
        let defaultScope = Scope(name: "All Work", organizations: [])
        scopes = [defaultScope]
        selectedScope = defaultScope
        attentionItems = []
        focusedRepo = UserDefaults.standard.string(forKey: DefaultsKey.focusedRepo) ?? ""
        reportScope = Self.loadReportScope()
        recentReportScopes = Self.loadRecentReportScopes()
        copilotTimeRange = Self.loadCopilotTimeRange()
        debugEnabled = UserDefaults.standard.object(forKey: DefaultsKey.debugEnabled) as? Bool ?? false
        refreshIntervalMinutes = max(
            UserDefaults.standard.integer(forKey: DefaultsKey.refreshIntervalMinutes),
            5
        )
        notificationsEnabled = UserDefaults.standard.object(forKey: DefaultsKey.notificationsEnabled) as? Bool ?? true
        actionsAlertsEnabled = UserDefaults.standard.object(forKey: DefaultsKey.actionsAlertsEnabled) as? Bool ?? true
        NotificationCenter.default.addObserver(
            forName: .refreshRequested,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in
                self?.refreshNow()
            }
        }
        restartAutoRefresh()
        Task {
            await refresh()
        }
        Task {
            await loadReportingScopeData()
        }
    }
}
