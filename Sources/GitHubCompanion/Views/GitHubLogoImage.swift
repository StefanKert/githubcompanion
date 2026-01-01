import AppKit
import SwiftUI

struct GitHubLogoImage: View {
    let size: CGFloat

    init(size: CGFloat = 16) {
        self.size = size
    }

    var body: some View {
        Image(systemName: "logo.github")
            .symbolRenderingMode(.monochrome)
            .font(.system(size: size, weight: .semibold))
            .frame(width: size, height: size)
    }
}
