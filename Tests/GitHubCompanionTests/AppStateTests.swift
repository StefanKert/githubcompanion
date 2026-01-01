@testable import GitHubCompanion
import XCTest

final class AppStateTests: XCTestCase {
    @MainActor
    func test_attentionSummary_groupsByKind() {
        let appState = AppState()
        appState.attentionItems = [
            AttentionItem(
                title: "Fix status indicator for OAuth",
                repo: "octo-org/companion",
                kind: .failingChecks,
                provider: .github,
                updatedAt: Date(),
                threadId: "thread-1",
                repositoryUrl: URL(string: "https://github.com/octo-org/companion")!
            ),
            AttentionItem(
                title: "Add dashboard filters",
                repo: "octo-org/companion",
                kind: .reviewRequested,
                provider: .github,
                updatedAt: Date(),
                threadId: "thread-2",
                repositoryUrl: URL(string: "https://github.com/octo-org/companion")!
            ),
            AttentionItem(
                title: "Clarify scope selection docs",
                repo: "side-projects/notes",
                kind: .mention,
                provider: .github,
                updatedAt: Date(),
                threadId: "thread-3",
                repositoryUrl: URL(string: "https://github.com/side-projects/notes")!
            ),
            AttentionItem(
                title: "Review dependency bump",
                repo: "octo-org/infra",
                kind: .stale,
                provider: .github,
                updatedAt: Date(),
                threadId: "thread-4",
                repositoryUrl: URL(string: "https://github.com/octo-org/infra")!
            )
        ]
        let summaryKinds = appState.attentionSummary.map(\.0)

        XCTAssertFalse(summaryKinds.isEmpty)
        XCTAssertTrue(summaryKinds.contains(.failingChecks))
        XCTAssertTrue(summaryKinds.contains(.reviewRequested))
        XCTAssertTrue(summaryKinds.contains(.mention))
        XCTAssertTrue(summaryKinds.contains(.stale))
    }

    @MainActor
    func test_focusStats_reportsCounts() {
        let appState = AppState()
        appState.attentionItems = [
            AttentionItem(
                title: "Review me",
                repo: "octo-org/companion",
                kind: .reviewRequested,
                provider: .github,
                updatedAt: Date(),
                threadId: "thread-1",
                repositoryUrl: URL(string: "https://github.com/octo-org/companion")!
            ),
            AttentionItem(
                title: "Failing",
                repo: "octo-org/companion",
                kind: .failingChecks,
                provider: .github,
                updatedAt: Date().addingTimeInterval(-10),
                threadId: "thread-2",
                repositoryUrl: URL(string: "https://github.com/octo-org/companion")!
            ),
            AttentionItem(
                title: "Mention",
                repo: "octo-org/companion",
                kind: .mention,
                provider: .github,
                updatedAt: Date().addingTimeInterval(-20),
                threadId: "thread-3",
                repositoryUrl: URL(string: "https://github.com/octo-org/companion")!
            )
        ]

        let stats = appState.focusStats(for: "octo-org/companion")
        XCTAssertEqual(stats.total, 3)
        XCTAssertEqual(stats.reviewRequested, 1)
        XCTAssertEqual(stats.failingChecks, 1)
        XCTAssertEqual(stats.mentions, 1)
    }

    @MainActor
    func test_reportScope_defaultsToFocusedRepo() {
        let appState = AppState()
        appState.attentionItems = [
            AttentionItem(
                title: "Review me",
                repo: "octo-org/companion",
                kind: .reviewRequested,
                provider: .github,
                updatedAt: Date(),
                threadId: "thread-1",
                repositoryUrl: URL(string: "https://github.com/octo-org/companion")!
            )
        ]
        appState.focusedRepo = "octo-org/companion"
        appState.reportScope = ReportScope()
        appState.applyFocusRepoToReportingScopeIfNeeded()

        XCTAssertEqual(appState.reportScope.organization, "octo-org")
    }
}
