import Foundation

extension AppState {
    func refreshActionsRuns() async {
        let repos = candidateActionRepos()
        guard !repos.isEmpty else {
            actionsRunsByRepo = [:]
            actionsLastError = nil
            return
        }
        actionsIsLoading = true
        actionsLastError = nil
        var updatedRuns = actionsRunsByRepo
        var errors: [String] = []

        await withTaskGroup(of: (String, Result<[GitHubActionsRun], Error>).self) { group in
            for repo in repos {
                group.addTask { [self] in
                    do {
                        let runs = try await actionsClient.fetchRuns(for: repo)
                        return (repo, .success(runs))
                    } catch {
                        return (repo, .failure(error))
                    }
                }
            }

            for await (repo, result) in group {
                switch result {
                case let .success(runs):
                    updatedRuns[repo] = runs
                case let .failure(error):
                    errors.append("\(repo): \(error.localizedDescription)")
                    logDebug("Actions fetch failed for \(repo): \(error.localizedDescription)")
                }
            }
        }

        actionsRunsByRepo = updatedRuns
        actionsIsLoading = false
        if !errors.isEmpty {
            actionsLastError = "GitHub Actions data unavailable for some repos."
            if updatedRuns.isEmpty {
                showToast("Actions data unavailable.")
            }
        }
        if actionsAlertsEnabled {
            await notifier.requestAuthorizationIfNeeded()
            sendActionsAlertsIfNeeded(from: updatedRuns)
        }
    }

    func candidateActionRepos() -> [String] {
        var repos: [String] = []
        if !focusedRepo.isEmpty {
            repos.append(focusedRepo)
        }
        let notificationRepos = attentionItems.map(\.repo)
        for repo in notificationRepos where !repos.contains(repo) {
            repos.append(repo)
        }
        return Array(repos.prefix(6))
    }

    func sendActionsAlertsIfNeeded(from runsByRepo: [String: [GitHubActionsRun]]) {
        for (repo, runs) in runsByRepo {
            guard let latestFailure = runs.first(where: { isFailureConclusion($0.conclusion) }) else {
                continue
            }
            if lastNotifiedActionIds.contains(latestFailure.id) {
                continue
            }
            notifier.send(
                title: "GitHub Actions failed",
                body: "\(repo) • \(latestFailure.name ?? "Workflow")",
                icon: .actionsFailed
            )
            showToast("Actions failed: \(repo)")
            lastNotifiedActionIds.insert(latestFailure.id)
        }
    }

    func latestRun(for repo: String) -> GitHubActionsRun? {
        actionsRunsByRepo[repo]?.first
    }

    func recentActionRuns(limit: Int) -> [ActionRunSummary] {
        let summaries = actionsRunsByRepo.flatMap { repo, runs in
            runs.map { ActionRunSummary(repo: repo, run: $0) }
        }
        let sorted = summaries.sorted { lhs, rhs in
            let leftDate = lhs.run.updatedAt ?? lhs.run.createdAt ?? .distantPast
            let rightDate = rhs.run.updatedAt ?? rhs.run.createdAt ?? .distantPast
            return leftDate > rightDate
        }
        return Array(sorted.prefix(limit))
    }

    func failingActionRuns() -> [ActionRunSummary] {
        actionsRunsByRepo.flatMap { repo, runs in
            runs.filter { isFailureConclusion($0.conclusion) }
                .map { ActionRunSummary(repo: repo, run: $0) }
        }
    }

    func isFailureConclusion(_ conclusion: String?) -> Bool {
        guard let conclusion else { return false }
        return ["failure", "cancelled", "timed_out", "action_required"].contains(conclusion)
    }

    func actionsUrl(for repo: String) -> URL? {
        URL(string: "https://github.com/\(repo)/actions")
    }

    func testActionsAlert() async {
        await notifier.requestAuthorizationIfNeeded()
        notifier.send(
            title: "GitHub Actions failed",
            body: "Test workflow • Sample repo",
            icon: .actionsFailed
        )
        showToast("Actions alert test sent.")
    }
}
