import Foundation

extension AppState {
    func copilotUsageDays() -> [CopilotUsageDay] {
        guard let usage = copilotUsage else { return [] }
        if let cutoff = Calendar.current.date(byAdding: .day, value: -copilotTimeRange.days + 1, to: Date()) {
            return usage.days.filter { $0.day >= cutoff }
        }
        return usage.days
    }

    func copilotReportingOrganization() -> String? {
        reportScope.organization ?? copilotUsage?.org
    }

    func refreshCopilotSeats() async {
        guard let org = copilotReportingOrganization(), !org.isEmpty else {
            copilotSeatLastError = "Select an org in Settings to load Copilot seats."
            return
        }
        copilotSeatIsLoading = true
        copilotSeatLastError = nil
        copilotSeatAssignments = []
        logDebug("Copilot seat fetch start for org: \(org).")
        defer { copilotSeatIsLoading = false }
        do {
            let seats = try await copilotSeatClient.fetchSeats(org: org)
            copilotSeatAssignments = seats
            logDebug("Copilot seats loaded: \(seats.count) for \(org).")
        } catch let error as CopilotSeatError {
            switch error {
            case .notAuthenticated:
                copilotSeatLastError = "Copilot seat auth required. Run gh auth login."
                showToast("Copilot seat auth required.")
            case .notAvailable:
                copilotSeatLastError = "Copilot seat data not accessible for \(org)."
                showToast("Copilot seats not accessible.")
            case .invalidResponse:
                copilotSeatLastError = "Copilot seat data unavailable."
                showToast("Copilot seats failed to load.")
            }
            logDebug("Copilot seat error: \(error.localizedDescription)")
        } catch {
            copilotSeatLastError = "Copilot seat data unavailable."
            logDebug("Copilot seat error: \(error.localizedDescription)")
            showToast("Copilot seats failed to load.")
        }
    }

    static func loadCopilotTimeRange() -> CopilotTimeRange {
        if let rawValue = UserDefaults.standard.string(forKey: DefaultsKey.copilotTimeRange) {
            if let range = CopilotTimeRange(rawValue: rawValue) {
                return range
            }
        }
        return .last30Days
    }
}
