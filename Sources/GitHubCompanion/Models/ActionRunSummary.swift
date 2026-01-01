import Foundation

struct ActionRunSummary: Hashable {
    let repo: String
    let run: GitHubActionsRun
}
