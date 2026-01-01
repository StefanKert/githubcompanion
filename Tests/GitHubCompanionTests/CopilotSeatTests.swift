@testable import GitHubCompanion
import XCTest

final class CopilotSeatTests: XCTestCase {
    func test_decodesSeatAssignments() throws {
        let json = """
        [
          {
            "assignee": {
              "login": "octo-user",
              "avatar_url": "https://avatars.githubusercontent.com/u/1?v=4",
              "html_url": "https://github.com/octo-user"
            },
            "assignee_type": "User",
            "plan_type": "business",
            "created_at": "2025-01-01T10:00:00Z",
            "last_activity_at": "2025-01-15T10:00:00Z",
            "last_activity_editor": "vscode",
            "updated_at": "2025-01-15T10:00:00Z"
          }
        ]
        """
        let data = Data(json.utf8)
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let seats = try decoder.decode([CopilotSeatAssignment].self, from: data)

        XCTAssertEqual(seats.count, 1)
        XCTAssertEqual(seats.first?.assignee?.login, "octo-user")
        XCTAssertEqual(seats.first?.lastActivityEditor, "vscode")
    }
}
