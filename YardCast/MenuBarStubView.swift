import SwiftUI

struct MenuBarLiveView: View {
    @Environment(AppModel.self) private var model
    @Environment(AppController.self) private var controller
    @Environment(\.openWindow) private var openWindow

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            LiveConditionsView(formatted: model.formattedLive(), compact: true)
            Divider()
            Button("Open dashboard") {
                openWindow(id: "dashboard")
            }
            Button("Settings…") {
                openWindow(id: "settings")
            }
        }
        .background(.windowBackground)
        .onAppear {
            controller.startIfNeeded(demoMode: ScreenshotMode.usesDemoData)
        }
    }
}