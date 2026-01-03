@testable import GitHubCompanion
import XCTest

final class GitHubIssuesClientTests: XCTestCase {
    func test_searchIssueCount_parsesIssueCount() throws {
        let output = """
        {
          "data": {
            "search": {
              "issueCount": 42
            }
          }
        }
        """

        let count = try GitHubIssuesClient.parseSearchIssueCount(from: output)

        XCTAssertEqual(count, 42)
    }

    func test_searchIssueCount_throwsOnGraphQLErrors() {
        let output = """
        {
          "errors": [
            {
              "message": "Something went wrong."
            }
          ]
        }
        """

        XCTAssertThrowsError(try GitHubIssuesClient.parseSearchIssueCount(from: output))
    }
}
