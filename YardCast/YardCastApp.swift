import SwiftUI

@main
struct YardCastApp: App {
    @State private var controller = AppController()

    init() {
        DispatchQueue.main.async {
            ApplicationIconInstaller.installFromBundle()
            if ScreenshotMode.isEnabled {
                ScreenshotMode.runImmediateCaptureIfNeeded()
            }
        }
    }

    var body: some Scene {
        WindowGroup("YardCast", id: "dashboard") {
            RootBootstrapView(controller: controller) {
                DashboardView()
            }
        }
        .defaultSize(width: 860, height: 640)
        .commands {
            CommandGroup(replacing: .appInfo) {
                Button("About YardCast") {}
            }
            CommandGroup(after: .appSettings) {
                Button("Settings…") {}
                    .keyboardShortcut(",", modifiers: [.command])
            }
        }

        MenuBarExtra("YardCast", systemImage: "cloud.sun") {
            MenuBarLiveView()
                .environment(controller.model)
                .environment(controller)
        }

        Window("Settings", id: "settings") {
            SettingsView(
                model: controller.model,
                onSaveToken: { token in
                    try? controller.coordinator.saveToken(token)
                },
                onSelectionChanged: {
                    controller.coordinator.applySelection()
                }
            )
            .environment(controller.model)
        }
        .defaultSize(width: 520, height: 580)

        Window("About YardCast", id: "about-yardcast") {
            AboutView()
        }
        .windowStyle(.hiddenTitleBar)
        .windowResizability(.contentSize)
        .defaultPosition(.center)
        .handlesExternalEvents(matching: [])
    }
}