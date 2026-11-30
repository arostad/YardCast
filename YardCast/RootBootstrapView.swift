import AppKit
import SwiftUI

struct RootBootstrapView<Content: View>: View {
    @Environment(\.openWindow) private var openWindow
    let controller: AppController
    @ViewBuilder var content: () -> Content

    var body: some View {
        content()
            .environment(controller.model)
            .environment(controller)
            .onAppear {
                let demo = ScreenshotMode.isEnabled
                controller.startIfNeeded(demoMode: demo)
                if demo {
                    NSApp.setActivationPolicy(.regular)
                    NSApp.activate(ignoringOtherApps: true)
                    openWindow(id: "dashboard")
                    openWindow(id: "settings")
                    ScreenshotMode.captureDelayedWindows()
                }
            }
    }
}