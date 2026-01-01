import SwiftUI

enum CopilotAccessGuidanceItems {
    static let noAccess: [String] = [
        "Confirm the org has Copilot Business or Enterprise enabled.",
        "Enable usage reporting in org settings (Copilot > Metrics).",
        "Refresh gh auth with admin scopes and authorize SSO if required."
    ]

    static let notAuthenticated: [String] = [
        "Run gh auth login for github.com.",
        "If already signed in, run gh auth refresh -s admin:org,read:org.",
        "Authorize the token in org SSO settings when prompted."
    ]
}

struct CopilotAccessGuidance: View {
    let items: [String]

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            ForEach(items, id: \.self) { item in
                Text("- \(item)")
                    .font(AppTheme.captionFont)
                    .foregroundStyle(AppTheme.textSecondary)
            }
        }
    }
}
