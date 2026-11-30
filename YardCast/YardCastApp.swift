import SwiftUI

@main
struct YardCastApp: App {
    @Environment(\.openWindow) private var openWindow

    var body: some Scene {
        WindowGroup("YardCast") {
            DashboardView()
                .frame(minWidth: 720, minHeight: 480)
        }
        .commands {
            CommandGroup(replacing: .appInfo) {
                Button("About YardCast") {
                    openWindow(id: "about-yardcast")
                }
            }
        }

        MenuBarExtra("YardCast", systemImage: "cloud.sun") {
            MenuBarStubView()
        }

        Window("About YardCast", id: "about-yardcast") {
            AboutView()
        }
        .windowStyle(.hiddenTitleBar)
        .windowResizability(.contentSize)
        .defaultPosition(.center)
        .handlesExternalEvents(matching: [])
    }
}