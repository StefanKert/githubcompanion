import Foundation

extension AppState {
    var attentionSummary: [(AttentionKind, [AttentionItem])] {
        AttentionKind.allCases.map { kind in
            (kind, attentionItems.filter { $0.kind == kind })
        }
        .filter { !$0.1.isEmpty }
    }

    func refresh() async {
        isLoading = true
        lastError = nil
        do {
            let notifications = try await client.fetchNotifications()
            let mapped = mapNotifications(notifications)
            attentionItems = mapped
            updateFocusedRepoIfNeeded()
            applyFocusRepoToReportingScopeIfNeeded()
            await refreshIssueMetrics()
            await refreshCopilotUsage()
            await finalizeRefresh(with: mapped)
        } catch {
            isLoading = false
            lastError = error.localizedDescription
            logError("Notifications refresh failed: \(error.localizedDescription)")
        }
    }

    func refreshNow() {
        Task {
            await refresh()
        }
    }

    func restartAutoRefresh() {
        refreshTask?.cancel()
        refreshTask = Task { [refreshIntervalMinutes] in
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: UInt64(refreshIntervalMinutes) * 60 * 1_000_000_000)
                await refresh()
            }
        }
    }

    private func refreshCopilotUsage() async {
        do {
            logDebug("Copilot usage fetch start for all orgs.")
            copilotUsage = try await copilotClient.fetchUsage(preferredOrg: nil)
            copilotAccessState = copilotUsage == nil ? .noAccess : .available
            if let usage = copilotUsage {
                logDebug("Copilot usage loaded for org: \(usage.org) (\(usage.days.count) days)")
            } else {
                logDebug("Copilot usage not available for selected org.")
            }
        } catch let error as CopilotUsageError {
            copilotUsage = nil
            switch error {
            case let .notAuthenticated(message):
                copilotAccessState = .notAuthenticated
                logDebug(message)
                showToast("Copilot auth required. Run gh auth login.")
            case let .notAvailable(message):
                copilotAccessState = .noAccess
                logDebug(message)
                showToast("Copilot usage not accessible for your orgs.")
            case let .invalidResponse(message):
                copilotAccessState = .error("Copilot usage unavailable.")
                logDebug(message)
                showToast("Copilot usage failed to load.")
            }
        } catch {
            copilotUsage = nil
            copilotAccessState = .error("Copilot usage unavailable.")
            logDebug("Copilot usage error: \(error.localizedDescription)")
            showToast("Copilot usage failed to load.")
        }
    }

    private func finalizeRefresh(with items: [AttentionItem]) async {
        await refreshActionsRuns()
        lastRefresh = Date()
        isLoading = false
        if notificationsEnabled {
            await notifier.requestAuthorizationIfNeeded()
            sendNotificationsIfNeeded(items: items)
        }
        Task { @MainActor in
            await hydrateAttentionCreators(for: items)
        }
    }

    private func refreshIssueMetrics() async {
        issuesIsLoading = true
        issuesLastError = nil
        let org = reportScope.organization
        guard let org, !org.isEmpty else {
            assignedIssuesCount = nil
            totalIssuesCount = nil
            issuesLastError = "Select an org to load issues."
            issuesIsLoading = false
            return
        }

        do {
            assignedIssuesCount = try await issuesClient.fetchAssignedIssueCount(org: org)
            totalIssuesCount = try await issuesClient.fetchOpenIssueCount(org: org)
            issuesIsLoading = false
        } catch let error as GitHubIssuesError {
            assignedIssuesCount = nil
            totalIssuesCount = nil
            issuesLastError = error.localizedDescription
            issuesIsLoading = false
            logError("Issues refresh failed: \(error.localizedDescription)")
        } catch {
            assignedIssuesCount = nil
            totalIssuesCount = nil
            issuesLastError = "Issues data unavailable."
            issuesIsLoading = false
            logError("Issues refresh failed: \(error.localizedDescription)")
        }
    }
}
