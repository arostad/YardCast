import SwiftUI

struct AboutView: View {
    var body: some View {
        VStack(spacing: 14) {
            Image(nsImage: NSApp.applicationIconImage)
                .resizable()
                .frame(width: 96, height: 96)
            Text("YardCast")
                .font(.system(size: 22, weight: .semibold, design: .default))
            Text("Version \(BuildInfo.version)")
                .font(.system(size: 13, design: .default))
                .foregroundStyle(.secondary)

            VStack(spacing: 6) {
                HStack(spacing: 4) {
                    Text("App created by")
                    Link("Andy Rostad", destination: URL(string: BuildInfo.githubProfileURL)!)
                }
                Link("Source", destination: URL(string: BuildInfo.sourceRepositoryURL)!)
                Link("Released under the MIT License", destination: URL(string: BuildInfo.licenseURL)!)
            }
            .font(.system(size: 12, design: .default))
            .multilineTextAlignment(.center)
        }
        .padding(28)
        .frame(width: 340)
        .background(.windowBackground)
    }
}

#Preview {
    AboutView()
}