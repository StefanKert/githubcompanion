@testable import GitHubCompanion
import XCTest

final class CopilotUsageTests: XCTestCase {
    func test_decodesCopilotUsageResponse() throws {
        let json = """
        [
          {
            "date": "2025-12-29",
            "total_active_users": 7,
            "total_engaged_users": 5,
            "copilot_ide_code_completions": {
              "editors": [
                {
                  "models": [
                    {
                      "languages": [
                        {
                          "total_code_suggestions": 120,
                          "total_code_acceptances": 80,
                          "total_code_lines_suggested": 1400,
                          "total_code_lines_accepted": 900
                        }
                      ]
                    }
                  ]
                }
              ]
            }
          }
        ]
        """
        let data = Data(json.utf8)
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .formatted(CopilotUsageDay.dateFormatter)
        let response = try decoder.decode([CopilotMetricsDay].self, from: data)

        XCTAssertEqual(response.count, 1)
        XCTAssertEqual(response.first?.totalActiveUsers, 7)
        let language = response.first?.copilotIdeCodeCompletions?.editors?.first?.models?.first?.languages?.first
        XCTAssertEqual(language?.totalCodeSuggestions, 120)
    }

    func test_decodesLegacyCopilotUsageResponse() throws {
        let json = """
        {
          "total_seats": 10,
          "total_active_users": 7,
          "total_engaged_users": 5,
          "usage_breakdown": [
            {
              "day": "2025-12-29",
              "total_suggestions_count": 120,
              "total_acceptances_count": 80,
              "total_lines_suggested": 1400,
              "total_lines_accepted": 900,
              "total_active_users": 4,
              "total_engaged_users": 3
            }
          ]
        }
        """
        let data = Data(json.utf8)
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .formatted(CopilotUsageDay.dateFormatter)
        let response = try decoder.decode(CopilotUsageResponse.self, from: data)

        XCTAssertEqual(response.totalSeats, 10)
        XCTAssertEqual(response.usageBreakdown.count, 1)
        XCTAssertEqual(response.usageBreakdown.first?.totalSuggestionsCount, 120)
    }

    func test_metrics_computesAcceptanceAndSeatPercents() {
        let days = [
            CopilotUsageDay(
                day: Date(),
                totalSuggestions: 100,
                totalAcceptances: 60,
                totalLinesSuggested: 1000,
                totalLinesAccepted: 700,
                totalActiveUsers: 4,
                totalEngagedUsers: 3
            )
        ]
        let usage = CopilotUsage(
            org: "octo-org",
            totalSeats: 10,
            totalActiveUsers: 4,
            totalEngagedUsers: 3,
            days: days
        )
        let metrics = usage.metrics(for: days)

        XCTAssertEqual(metrics.totalSuggestions, 100)
        XCTAssertEqual(metrics.totalAcceptances, 60)
        XCTAssertEqual(metrics.acceptanceRate, 0.6)
        XCTAssertEqual(metrics.activeSeatPercent, 0.4)
        XCTAssertEqual(metrics.engagedSeatPercent, 0.3)
    }

    func test_trendComputesAcceptanceRate() {
        let date = Date()
        let days = [
            CopilotUsageDay(
                day: date,
                totalSuggestions: 50,
                totalAcceptances: 25,
                totalLinesSuggested: 0,
                totalLinesAccepted: 0,
                totalActiveUsers: 2,
                totalEngagedUsers: 1
            )
        ]
        let usage = CopilotUsage(
            org: "octo-org",
            totalSeats: 4,
            totalActiveUsers: 2,
            totalEngagedUsers: 1,
            days: days
        )
        let trend = usage.trend(for: days)

        XCTAssertEqual(trend.first?.day, date)
        XCTAssertEqual(trend.first?.acceptanceRate, 0.5)
        XCTAssertEqual(trend.first?.activeSeatPercent, 0.5)
        XCTAssertEqual(trend.first?.engagedSeatPercent, 0.25)
    }

    func test_insights_detectsAcceptanceDrop() {
        let today = Date()
        let days = (0 ..< 8).map { offset in
            CopilotUsageDay(
                day: Calendar.current.date(byAdding: .day, value: -offset, to: today) ?? today,
                totalSuggestions: 100,
                totalAcceptances: offset < 4 ? 90 : 50,
                totalLinesSuggested: 0,
                totalLinesAccepted: 0,
                totalActiveUsers: 2,
                totalEngagedUsers: 1
            )
        }
        let usage = CopilotUsage(
            org: "octo-org",
            totalSeats: 10,
            totalActiveUsers: 2,
            totalEngagedUsers: 1,
            days: days
        )
        let insights = usage.insights(for: days)

        XCTAssertTrue(insights.contains { $0.title == "Acceptance rate dropped" })
    }
}
