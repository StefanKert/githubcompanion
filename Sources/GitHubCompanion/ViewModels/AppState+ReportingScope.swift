import Foundation

extension AppState {
    func loadReportingScopeData(force: Bool = false) async {
        if !force, let lastFetched = scopeLastFetched, Date().timeIntervalSince(lastFetched) < 900 {
            return
        }

        let organizations = await (try? scopeClient.fetchOrganizations()) ?? []
        reportOrganizations = organizations
        if reportScope.organization == nil {
            reportScope.organization = focusedRepo.components(separatedBy: "/").first
                ?? organizations.first?.login
        }

        scopeLastFetched = Date()
    }

    func setReportOrganization(_ org: String?) {
        var updatedScope = reportScope
        if updatedScope.organization != org {
            updatedScope.organization = org
            reportScope = updatedScope
            Task {
                await loadReportingScopeData(force: true)
            }
        }
    }

    func pinReportScope() {
        var updatedScope = reportScope
        updatedScope.isPinned.toggle()
        reportScope = updatedScope
        updateRecentScopes(with: updatedScope)
    }

    func applyReportScope(_ scope: ReportScope) {
        reportScope = scope
        Task {
            await loadReportingScopeData(force: true)
        }
    }

    func updateRecentScopes(with scope: ReportScope) {
        var updated = recentReportScopes.filter { $0 != scope }
        updated.insert(scope, at: 0)
        if updated.count > 5 {
            updated = Array(updated.prefix(5))
        }
        recentReportScopes = updated
    }

    func persistReportScope() {
        updateRecentScopes(with: reportScope)
        if let data = try? JSONEncoder().encode(reportScope) {
            UserDefaults.standard.set(data, forKey: DefaultsKey.reportScope)
        }
    }

    func persistRecentReportScopes() {
        if let data = try? JSONEncoder().encode(recentReportScopes) {
            UserDefaults.standard.set(data, forKey: DefaultsKey.recentReportScopes)
        }
    }

    func logDebug(_ message: String) {
        guard debugEnabled else { return }
        let timestamp = Date().formatted(date: .abbreviated, time: .standard)
        let entry = "[\(timestamp)] \(message)"
        debugMessages.insert(entry, at: 0)
        if debugMessages.count > 200 {
            debugMessages = Array(debugMessages.prefix(200))
        }
        Task {
            await FileLogger.shared.log(level: "DEBUG", message: message)
        }
    }

    func logError(_ message: String) {
        Task {
            await FileLogger.shared.log(level: "ERROR", message: message)
        }
    }

    func showToast(_ message: String) {
        toastMessage = message
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 3_000_000_000)
            if toastMessage == message {
                toastMessage = nil
            }
        }
    }

    static func loadReportScope() -> ReportScope {
        if let data = UserDefaults.standard.data(forKey: DefaultsKey.reportScope) {
            if let scope = try? JSONDecoder().decode(ReportScope.self, from: data) {
                return scope
            }
        }
        return ReportScope()
    }

    static func loadRecentReportScopes() -> [ReportScope] {
        if let data = UserDefaults.standard.data(forKey: DefaultsKey.recentReportScopes) {
            if let scopes = try? JSONDecoder().decode([ReportScope].self, from: data) {
                return scopes
            }
        }
        return []
    }
}
