import Charts
import SwiftUI
import YardCastCore

struct DashboardView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("YardCast dashboard")
                .font(.system(.largeTitle, design: .default))
            Text("Phase 0 skeleton. Station discovery, live UDP, and API hooks land in a later phase.")
                .font(.system(.body, design: .default))
                .foregroundStyle(.secondary)

            Chart {
                LineMark(
                    x: .value("Time", 0),
                    y: .value("Wind (m/s)", 0.0)
                )
                LineMark(
                    x: .value("Time", 1),
                    y: .value("Wind (m/s)", UnitConversions.metersPerSecondToMilesPerHour(0.22))
                )
            }
            .chartXAxis(.hidden)
            .chartYAxisLabel("Wind (mph, doc sample)")
            .frame(height: 140)

            Spacer()
        }
        .padding(24)
    }
}

#Preview {
    DashboardView()
}