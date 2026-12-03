import SwiftUI
import YardCastCore

struct DashboardView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                HStack {
                    Text("YardCast")
                        .font(.custom("Helvetica Neue", size: 28, relativeTo: .largeTitle))
                        .fontWeight(.semibold)
                    if model.isDemoMode {
                        Text("Demo data")
                            .font(.caption)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(.quaternary, in: Capsule())
                    }
                    Spacer()
                }

                LiveConditionsView(formatted: model.formattedLive())
            }
            .padding(24)
        }
        .background(backgroundMaterial)
        .navigationTitle("Dashboard")
    }

    private var backgroundMaterial: some View {
        ZStack {
            Color(nsColor: .windowBackgroundColor).opacity(colorScheme == .dark ? 0.35 : 0.15)
            Rectangle().fill(.ultraThinMaterial)
        }
        .ignoresSafeArea()
    }
}