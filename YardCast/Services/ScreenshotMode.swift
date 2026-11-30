import AppKit
import Foundation

enum ScreenshotMode {
    static var isEnabled: Bool {
        ProcessInfo.processInfo.arguments.contains("-YardCastScreenshotMode")
            || ProcessInfo.processInfo.environment["YARDCAST_DEMO_DATA"] == "1"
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
        Task {
            try? await Task.sleep(nanoseconds: 2_000_000_000)
            captureWindows()
        }
    }

    @MainActor
    private static func captureWindows() {
        try? FileManager.default.createDirectory(at: outputDirectory, withIntermediateDirectories: true)
        for app in NSApplication.shared.windows {
            let scale = app.backingScaleFactor
            guard let rep = app.contentView?.bitmapImageRepForCachingDisplay(in: app.contentView?.bounds ?? .zero) else { continue }
            app.contentView?.cacheDisplay(in: app.contentView?.bounds ?? .zero, to: rep)
            let image = NSImage(size: rep.size)
            image.addRepresentation(rep)
            let mode = NSApp.effectiveAppearance.name == .darkAqua ? "dark" : "light"
            let title = (app.title.isEmpty ? "window" : app.title)
                .lowercased()
                .replacingOccurrences(of: " ", with: "-")
            let url = outputDirectory.appendingPathComponent("\(title)-\(mode)@\(Int(scale))x.png")
            if let tiff = image.tiffRepresentation,
               let bitmap = NSBitmapImageRep(data: tiff),
               let data = bitmap.representation(using: .png, properties: [:]) {
                try? data.write(to: url)
            }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            NSApp.terminate(nil)
        }
    }
}