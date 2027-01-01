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

    private static var appearanceToken: String {
        ProcessInfo.processInfo.environment["YARDCAST_SCREENSHOT_APPEARANCE"] ?? "light"
    }

    @MainActor
    static func captureDelayedWindows() {
        renderAllScreenshots()
    }

    @MainActor
    static func runImmediateCaptureIfNeeded() {
        guard isEnabled else { return }
        NSApp.setActivationPolicy(.accessory)
        NSApp.appearance = nsAppearance(for: appearanceToken)
        ApplicationIconInstaller.installFromBundle()
        renderAllScreenshots()
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            NSApp.terminate(nil)
        }
    }

    @MainActor
    private static func renderAllScreenshots() {
        try? FileManager.default.createDirectory(at: outputDirectory, withIntermediateDirectories: true)
        let mode = appearanceToken
        let nsAppearance = nsAppearance(for: mode)
        let colorScheme: ColorScheme = mode == "dark" ? .dark : .light
        NSApp.appearance = nsAppearance

        let controller = AppController()
        controller.startIfNeeded(demoMode: true)
        let model = controller.model

        let specs: [(baseName: String, size: CGSize, view: AnyView)] = [
            (
                "dashboard",
                CGSize(width: 860, height: 640),
                AnyView(
                    DashboardView()
                        .environment(model)
                        .frame(width: 860, height: 640)
                )
            ),
            (
                "settings",
                CGSize(width: 520, height: 580),
                AnyView(
                    SettingsView(model: model, onSaveToken: { _ in }, onSelectionChanged: {})
                        .frame(width: 520, height: 580)
                )
            ),
            (
                "menu-bar-popover",
                CGSize(width: 320, height: 200),
                AnyView(
                    MenuBarLiveView()
                        .environment(model)
                        .environment(controller)
                        .frame(width: 320, height: 200)
                )
            ),
            (
                "about",
                CGSize(width: 500, height: 220),
                AnyView(AboutView().frame(width: 500, height: 220, alignment: .topLeading))
            ),
        ]

        for spec in specs {
            writePNG(
                baseName: spec.baseName,
                mode: mode,
                size: spec.size,
                scale: 2,
                suffix: "@2x",
                appearance: nsAppearance,
                colorScheme: colorScheme,
                content: spec.view
            )
            writePNG(
                baseName: "\(spec.baseName)-window",
                mode: mode,
                size: spec.size,
                scale: 1,
                suffix: "@1x",
                appearance: nsAppearance,
                colorScheme: colorScheme,
                content: spec.view
            )
        }
    }

    @MainActor
    private static func writePNG(
        baseName: String,
        mode: String,
        size: CGSize,
        scale: CGFloat,
        suffix: String,
        appearance: NSAppearance,
        colorScheme: ColorScheme,
        content: AnyView
    ) {
        guard let data = renderHostingPNG(
            content: content,
            size: size,
            scale: scale,
            appearance: appearance,
            colorScheme: colorScheme
        ) else {
            return
        }
        let url = outputDirectory.appendingPathComponent("\(baseName)-\(mode)\(suffix).png")
        try? data.write(to: url)
    }

    @MainActor
    private static func renderHostingPNG(
        content: AnyView,
        size: CGSize,
        scale: CGFloat,
        appearance: NSAppearance,
        colorScheme: ColorScheme
    ) -> Data? {
        let rooted = content
            .environment(\.colorScheme, colorScheme)
            .preferredColorScheme(colorScheme)

        let hosting = NSHostingView(rootView: rooted)
        let pixelSize = CGSize(width: size.width * scale, height: size.height * scale)
        hosting.frame = CGRect(origin: .zero, size: size)
        hosting.appearance = appearance
        hosting.setFrameSize(size)

        let window = NSWindow(
            contentRect: CGRect(origin: .zero, size: size),
            styleMask: [.borderless],
            backing: .buffered,
            defer: false
        )
        window.appearance = appearance
        window.backgroundColor = colorScheme == .dark ? NSColor.windowBackgroundColor : NSColor.windowBackgroundColor
        window.contentView = hosting
        window.setContentSize(size)
        window.makeKeyAndOrderFront(nil)
        window.displayIfNeeded()

        hosting.needsLayout = true
        hosting.layoutSubtreeIfNeeded()
        hosting.displayIfNeeded()

        let deadline = Date().addingTimeInterval(0.4)
        while Date() < deadline {
            RunLoop.current.run(mode: .default, before: Date().addingTimeInterval(0.01))
        }

        guard let rep = NSBitmapImageRep(
            bitmapDataPlanes: nil,
            pixelsWide: Int(pixelSize.width),
            pixelsHigh: Int(pixelSize.height),
            bitsPerSample: 8,
            samplesPerPixel: 4,
            hasAlpha: true,
            isPlanar: false,
            colorSpaceName: .deviceRGB,
            bytesPerRow: 0,
            bitsPerPixel: 0
        ) else {
            return nil
        }
        rep.size = size

        guard let context = NSGraphicsContext(bitmapImageRep: rep) else { return nil }
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = context
        context.cgContext.scaleBy(x: scale, y: scale)
        appearance.performAsCurrentDrawingAppearance {
            NSColor.windowBackgroundColor.setFill()
            NSBezierPath(rect: NSRect(origin: .zero, size: size)).fill()
        }
        hosting.cacheDisplay(in: hosting.bounds, to: rep)
        NSGraphicsContext.restoreGraphicsState()

        return rep.representation(using: .png, properties: [:])
    }

    private static func nsAppearance(for mode: String) -> NSAppearance {
        let name: NSAppearance.Name = mode == "dark" ? .darkAqua : .aqua
        guard let appearance = NSAppearance(named: name) else {
            preconditionFailure("missing \(name.rawValue) appearance")
        }
        return appearance
    }
}