@testable import GitHubCompanion
import XCTest

final class NotificationMappingTests: XCTestCase {
    func test_attentionKind_fromReason() {
        XCTAssertEqual(AttentionKind(reason: "review_requested"), .reviewRequested)
        XCTAssertEqual(AttentionKind(reason: "mention"), .mention)
        XCTAssertEqual(AttentionKind(reason: "ci_activity"), .failingChecks)
        XCTAssertEqual(AttentionKind(reason: "dependency_alert"), .failingChecks)
        XCTAssertEqual(AttentionKind(reason: "unknown_reason"), .other)
    }

    @MainActor
    func test_mapNotifications_setsThreadAndUrls() {
        let subjectUrl = URL(string: "https://api.github.com/repos/octo/repo/issues/1")
        let repoUrl = URL(string: "https://github.com/octo/repo")!
        let notification = GitHubNotification(
            id: "thread-1",
            reason: "mention",
            subject: GitHubNotificationSubject(title: "Issue title", type: "Issue", url: subjectUrl),
            repository: GitHubNotificationRepository(fullName: "octo/repo", htmlUrl: repoUrl),
            updatedAt: Date()
        )
        let appState = AppState()

        let items = appState.mapNotifications([notification])

        XCTAssertEqual(items.count, 1)
        XCTAssertEqual(items.first?.threadId, "thread-1")
        XCTAssertEqual(items.first?.subjectUrl, subjectUrl)
        XCTAssertEqual(items.first?.subjectType, "Issue")
        XCTAssertEqual(items.first?.repositoryUrl, repoUrl)
    }
}
