import SwiftUI

struct MenuBarStubView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("YardCast")
                .font(.headline)
            Text("Menu bar readout stub")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Divider()
            Button("Open dashboard") {
                NSApp.activate(ignoringOtherApps: true)
            }
            Button("Quit YardCast") {
                NSApplication.shared.terminate(nil)
            }
        }
        .padding(12)
    }
}