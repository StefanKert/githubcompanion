@testable import GitHubCompanion
import XCTest

final class GitHubActionsTests: XCTestCase {
    func test_decodesActionsRunsResponse() throws {
        let json = """
        {
          "workflow_runs": [
            {
              "id": 100,
              "name": "CI",
              "status": "completed",
              "conclusion": "failure",
              "html_url": "https://github.com/octo/repo/actions/runs/100",
              "head_branch": "main",
              "event": "push",
              "run_number": 42,
              "created_at": "2025-12-01T10:00:00Z",
              "updated_at": "2025-12-01T10:05:00Z",
              "actor": {
                "login": "octo-user",
                "avatar_url": "https://avatars.githubusercontent.com/u/1?v=4"
              }
            }
          ]
        }
        """
        let data = Data(json.utf8)
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let response = try decoder.decode(GitHubActionsRunsResponse.self, from: data)

        XCTAssertEqual(response.workflowRuns.count, 1)
        XCTAssertEqual(response.workflowRuns.first?.id, 100)
        XCTAssertEqual(response.workflowRuns.first?.conclusion, "failure")
        XCTAssertEqual(response.workflowRuns.first?.headBranch, "main")
    }
}
