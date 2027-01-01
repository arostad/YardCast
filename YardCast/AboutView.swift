import SwiftUI

struct AboutView: View {
    private let descriptionText =
        "Live, forecast, and history data from your Tempest weather station."

    var body: some View {
        HStack(alignment: .top, spacing: 18) {
            AppBrandIconView()

            VStack(alignment: .leading, spacing: 8) {
                Text("YardCast")
                    .font(ycFont(.title2).weight(.bold))
                Text("Version \(BuildInfo.version)")
                    .font(ycFont(.body).weight(.bold))

                Link("GitHub project page", destination: URL(string: BuildInfo.sourceRepositoryURL)!)
                    .font(ycFont(.subheadline))

                Text(descriptionText)
                    .font(ycFont(.body))
                    .foregroundStyle(.primary)
                    .fixedSize(horizontal: false, vertical: true)

                HStack(spacing: 4) {
                    Text("App created by")
                        .font(ycFont(.caption))
                    Link("Andy Rostad", destination: URL(string: BuildInfo.githubProfileURL)!)
                        .font(ycFont(.caption))
                }

                Link("Released under the MIT License", destination: URL(string: BuildInfo.licenseURL)!)
                    .font(ycFont(.caption))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(28)
        .frame(width: 500, alignment: .topLeading)
        .background(.windowBackground)
    }

    private func ycFont(_ style: Font.TextStyle) -> Font {
        Font.custom("Helvetica Neue", size: fontSize(for: style), relativeTo: style)
    }

    private func fontSize(for style: Font.TextStyle) -> CGFloat {
        switch style {
        case .title2: return 22
        case .body: return 13
        case .subheadline: return 12
        case .caption: return 11
        default: return 13
        }
    }
}

#Preview {
    AboutView()
}