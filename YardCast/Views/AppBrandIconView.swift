import SwiftUI

/// About-window brand mark with light/dark artwork from the asset catalog (not `NSApp.applicationIconImage`).
struct AppBrandIconView: View {
    var size: CGFloat = 96

    var body: some View {
        Image("AboutAppIcon")
            .resizable()
            .interpolation(.high)
            .frame(width: size, height: size)
            .accessibilityLabel("YardCast app icon")
    }
}