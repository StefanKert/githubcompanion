import Foundation

extension AppState {
    func updateFocusedRepoIfNeeded() {
        let repos = availableRepos
        if repos.isEmpty {
            focusedRepo = ""
            return
        }
        if focusedRepo.isEmpty || !repos.contains(focusedRepo) {
            focusedRepo = repos[0]
        }
    }

    func applyFocusRepoToReportingScopeIfNeeded() {
        guard !focusedRepo.isEmpty else { return }
        if reportScope.organization == nil {
            var updatedScope = reportScope
            updatedScope.organization = focusedRepo.components(separatedBy: "/").first
            reportScope = updatedScope
        }
    }

    var availableRepos: [String] {
        Array(Set(attentionItems.map(\.repo))).sorted()
    }

    func focusStats(for repo: String) -> FocusRepoStats {
        let items = attentionItems.filter { $0.repo == repo }
        let failing = items.count(where: { $0.kind == .failingChecks })
        let review = items.count(where: { $0.kind == .reviewRequested })
        let mentions = items.count(where: { $0.kind == .mention })
        let other = items.count(where: { $0.kind == .other })
        let lastUpdated = items.map(\.updatedAt).max()
        return FocusRepoStats(
            repo: repo,
            total: items.count,
            failingChecks: failing,
            reviewRequested: review,
            mentions: mentions,
            other: other,
            lastUpdated: lastUpdated
        )
    }

    func focusState(for repo: String) -> String {
        let stats = focusStats(for: repo)
        if stats.failingChecks > 0 {
            return "Failing checks detected"
        }
        if stats.reviewRequested > 0 {
            return "Reviews requested"
        }
        if stats.mentions > 0 {
            return "Mentions pending"
        }
        if stats.total == 0 {
            return "No activity"
        }
        return "Quiet for now"
    }
}
