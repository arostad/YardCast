import AppKit

enum ApplicationIconInstaller {
    /// Loads the icon compiled into this `.app` bundle (requires `CFBundleIconName` + App Icon catalog).
    @MainActor
    static func installFromBundle() {
        let bundlePath = Bundle.main.bundlePath
        let icon = NSWorkspace.shared.icon(forFile: bundlePath)
        guard icon.size.width > 32, icon.size.height > 32 else { return }
        icon.size = NSSize(width: 512, height: 512)
        NSApp.applicationIconImage = icon
    }
}