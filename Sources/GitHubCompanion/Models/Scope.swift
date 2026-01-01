import Foundation

struct Scope: Identifiable, Hashable {
    let id: UUID
    var name: String
    var organizations: [String]
    var includedRepos: [String]
    var excludedRepos: [String]

    init(name: String, organizations: [String], includedRepos: [String] = [], excludedRepos: [String] = []) {
        id = UUID()
        self.name = name
        self.organizations = organizations
        self.includedRepos = includedRepos
        self.excludedRepos = excludedRepos
    }
}
