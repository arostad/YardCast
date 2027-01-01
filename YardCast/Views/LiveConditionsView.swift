import SwiftUI
import YardCastCore

struct LiveConditionsView: View {
    let formatted: FormattedLiveConditions?
    var compact: Bool = false

    var body: some View {
        Group {
            if let formatted {
                if compact {
                    compactBody(formatted)
                } else {
                    fullBody(formatted)
                }
            } else {
                ContentUnavailableView("No live data yet", systemImage: "antenna.radiowaves.left.and.right", description: Text("Choose a station in Settings or wait for the next observation."))
            }
        }
    }

  @ViewBuilder
    private func fullBody(_ f: FormattedLiveConditions) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            header(f)
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 160), spacing: 12)], spacing: 12) {
                metricCard(title: "Temperature", value: f.temperature)
                metricCard(title: "Feels like", value: f.feelsLike)
                metricCard(title: "Humidity", value: f.humidity)
                metricCard(title: "Dew point", value: f.dewPoint)
                metricCard(title: "Wind average", value: f.windAvg)
                metricCard(title: "Wind gust", value: f.windGust)
                metricCard(title: "Wind direction", value: f.windDirection)
                metricCard(title: "Rapid wind", value: f.rapidWind)
                metricCard(title: "Pressure", value: "\(f.pressure) · \(f.pressureTrend)")
                metricCard(title: "Rain today", value: f.rainToday)
                metricCard(title: "UV index", value: f.uv)
                metricCard(title: "Solar radiation", value: f.solar)
                metricCard(title: "Lightning", value: f.lightning)
                metricCard(title: "Battery", value: f.battery)
            }
        }
    }

    private func compactBody(_ f: FormattedLiveConditions) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(f.temperature).font(ycFont(.title3)).bold()
                Text(f.windAvg).font(ycFont(.body))
                Spacer()
                Text(f.sourceLabel).font(ycFont(.caption)).foregroundStyle(.secondary)
            }
            Text("Humidity \(f.humidity) · Pressure \(f.pressure)")
                .font(ycFont(.caption))
                .foregroundStyle(.secondary)
            Text("Updated \(f.lastUpdate)")
                .font(ycFont(.caption2))
                .foregroundStyle(.tertiary)
        }
        .padding(12)
        .frame(width: 320)
    }

    private func header(_ f: FormattedLiveConditions) -> some View {
        HStack(alignment: .firstTextBaseline) {
            Text("Current conditions")
                .font(ycFont(.title2).weight(.semibold))
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                Label(f.sourceLabel, systemImage: f.sourceLabel == "Local" ? "wifi" : "cloud")
                    .font(ycFont(.subheadline))
                    .foregroundStyle(.secondary)
                Text("Updated \(f.lastUpdate)")
                    .font(ycFont(.caption))
                    .foregroundStyle(.tertiary)
            }
        }
    }

    private func metricCard(title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(ycFont(.caption))
                .foregroundStyle(.secondary)
            Text(value)
                .font(ycFont(.title3).weight(.medium))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
    }

    private func ycFont(_ style: Font.TextStyle) -> Font {
        Font.custom("Helvetica Neue", size: fontSize(for: style), relativeTo: style)
    }

    private func fontSize(for style: Font.TextStyle) -> CGFloat {
        switch style {
        case .title2: return 22
        case .title3: return 20
        case .body: return 13
        case .subheadline: return 12
        case .caption: return 11
        case .caption2: return 10
        default: return 13
        }
    }
}