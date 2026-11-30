import AppKit
import SwiftUI

enum ScreenshotMode {
    static var isEnabled: Bool {
        ProcessInfo.processInfo.arguments.contains("-YardCastScreenshotMode")
    }

    static var usesDemoData: Bool {
        isEnabled || ProcessInfo.processInfo.environment["YARDCAST_DEMO_DATA"] == "1"
    }

    static var outputDirectory: URL {
        if let path = ProcessInfo.processInfo.environment["YARDCAST_SCREENSHOT_DIR"] {
            return URL(fileURLWithPath: path, isDirectory: true)
        }
        return URL(fileURLWithPath: FileManager.default.currentDirectoryPath, isDirectory: true)
            .appendingPathComponent("ui-screenshots", isDirectory: true)
    }

    @MainActor
    static func captureDelayedWindows() {
        applyAppearanceFromEnvironment()
        renderHeadlessScreenshots()
        captureWindowsIfPresent()
    }

    @MainActor
    static func runImmediateCaptureIfNeeded() {
        guard isEnabled else { return }
        NSApp.setActivationPolicy(.accessory)
        applyAppearanceFromEnvironment()
        renderHeadlessScreenshots()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            NSApp.terminate(nil)
        }
    }

    @MainActor
    private static func applyAppearanceFromEnvironment() {
        guard let mode = ProcessInfo.processInfo.environment["YARDCAST_SCREENSHOT_APPEARANCE"] else { return }
        let appearance: NSAppearance.Name = mode == "dark" ? .darkAqua : .aqua
        NSApp.appearance = NSAppearance(named: appearance)
    }

    @MainActor
    private static func renderHeadlessScreenshots() {
        try? FileManager.default.createDirectory(at: outputDirectory, withIntermediateDirectories: true)
        let mode = NSApp.effectiveAppearance.name == .darkAqua ? "dark" : "light"
        let model = demoModel()

        let scenes: [(String, AnyView)] = [
            ("dashboard", AnyView(DashboardView().environment(model).frame(width: 860, height: 640))),
            ("settings", AnyView(SettingsView(model: model, onSaveToken: { _ in }, onSelectionChanged: {}).frame(width: 520, height: 580))),
            ("menu-bar-popover", AnyView(MenuBarLiveView().environment(model).environment(AppController()).frame(width: 320))),
        ]

        for (name, view) in scenes {
            let renderer = ImageRenderer(content: view)
            renderer.scale = 2
            guard let image = renderer.nsImage,
                  let tiff = image.tiffRepresentation,
                  let bitmap = NSBitmapImageRep(data: tiff),
                  let data = bitmap.representation(using: .png, properties: [:]) else {
                continue
            }
            let url = outputDirectory.appendingPathComponent("\(name)-\(mode)@2x.png")
            try? data.write(to: url)
        }
    }

    @MainActor
    private static func demoModel() -> AppModel {
        let model = AppModel()
        model.isDemoMode = true
        model.locations = DemoLiveDataSource.sampleLocations
        model.selectedLocationID = model.locations.first?.id
        model.liveConditions = DemoLiveDataSource.conditions()
        model.discoveredHubs = DemoLiveDataSource.sampleHubs
        model.cloudStations = DemoLiveDataSource.sampleStations
        model.tokenConfigured = true
        return model
    }

    @MainActor
    private static func captureWindowsIfPresent() {
        for window in NSApplication.shared.windows {
            let scale = window.backingScaleFactor
            guard let rep = window.contentView?.bitmapImageRepForCachingDisplay(in: window.contentView?.bounds ?? .zero) else { continue }
            window.contentView?.cacheDisplay(in: window.contentView?.bounds ?? .zero, to: rep)
            let image = NSImage(size: rep.size)
            image.addRepresentation(rep)
            let mode = NSApp.effectiveAppearance.name == .darkAqua ? "dark" : "light"
            let title = (window.title.isEmpty ? "window" : window.title)
                .lowercased()
                .replacingOccurrences(of: " ", with: "-")
            let url = outputDirectory.appendingPathComponent("\(title)-window-\(mode)@\(Int(scale))x.png")
            if let tiff = image.tiffRepresentation,
               let bitmap = NSBitmapImageRep(data: tiff),
               let data = bitmap.representation(using: .png, properties: [:]) {
                try? data.write(to: url)
            }
        }
        if ProcessInfo.processInfo.arguments.contains("-YardCastScreenshotMode") {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                NSApp.terminate(nil)
            }
        }
    }
}