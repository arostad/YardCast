import Foundation

public struct FormattedLiveConditions: Sendable, Equatable {
    public let temperature: String
    public let feelsLike: String
    public let humidity: String
    public let dewPoint: String
    public let windAvg: String
    public let windGust: String
    public let windDirection: String
    public let rapidWind: String
    public let pressure: String
    public let pressureTrend: String
    public let rainToday: String
    public let uv: String
    public let solar: String
    public let lightning: String
    public let battery: String
    public let sourceLabel: String
    public let lastUpdate: String
}

public enum LiveConditionsFormatting: Sendable {
    public static func format(_ conditions: LiveConditions, units: UnitPreferences, now: Date = Date()) -> FormattedLiveConditions {
        let temp = formatTemperature(conditions.airTemperatureC, unit: units.temperature)
        let feels = formatTemperature(conditions.feelsLikeC, unit: units.temperature)
        let dew = formatTemperature(conditions.dewPointC, unit: units.temperature)
        let humidity = conditions.relativeHumidityPercent.map { String(format: "%.0f%%", $0) } ?? "—"
        let windAvg = formatWind(conditions.windAvgMPS, unit: units.wind)
        let windGust = formatWind(conditions.windGustMPS, unit: units.wind)
        let windDir = conditions.windDirectionDegrees.map { compass($0) } ?? "—"
        let rapid = formatWind(conditions.rapidWindMPS, unit: units.wind)
        let pressure = formatPressure(conditions.stationPressureMB, unit: units.pressure)
        let rain = formatRain(conditions.rainTodayMM, unit: units.rain)
        let uv = conditions.uvIndex.map { String(format: "%.1f", $0) } ?? "—"
        let solar = conditions.solarRadiation.map { String(format: "%.0f W/m²", $0) } ?? "—"
        let lightning = formatLightning(strikeAt: conditions.lastLightningStrikeAt, distanceKM: conditions.lastLightningDistanceKM, unit: units.distance, now: now)
        let battery = conditions.batteryVolts.map { String(format: "%.2f V", $0) } ?? "—"
        let age = timeAgo(since: conditions.updatedAt, now: now)
        let source: String
        switch conditions.source {
        case .local: source = "Local"
        case .cloud: source = "Cloud"
        case .demo: source = "Demo data"
        }
        return FormattedLiveConditions(
            temperature: temp,
            feelsLike: feels,
            humidity: humidity,
            dewPoint: dew,
            windAvg: windAvg,
            windGust: windGust,
            windDirection: windDir,
            rapidWind: rapid,
            pressure: pressure,
            pressureTrend: conditions.pressureTrend.rawValue.capitalized,
            rainToday: rain,
            uv: uv,
            solar: solar,
            lightning: lightning,
            battery: battery,
            sourceLabel: source,
            lastUpdate: age
        )
    }

    private static func formatTemperature(_ celsius: Double?, unit: TemperatureUnit) -> String {
        guard let celsius else { return "—" }
        switch unit {
        case .celsius:
            return String(format: "%.1f °C", celsius)
        case .fahrenheit:
            return String(format: "%.1f °F", UnitConversions.celsiusToFahrenheit(celsius))
        }
    }

    private static func formatWind(_ mps: Double?, unit: WindUnit) -> String {
        guard let mps else { return "—" }
        switch unit {
        case .metersPerSecond:
            return String(format: "%.1f m/s", mps)
        case .milesPerHour:
            return String(format: "%.1f mph", UnitConversions.metersPerSecondToMilesPerHour(mps))
        case .kilometersPerHour:
            return String(format: "%.1f km/h", UnitConversions.metersPerSecondToKilometersPerHour(mps))
        case .knots:
            return String(format: "%.1f kt", UnitConversions.metersPerSecondToKnots(mps))
        }
    }

    private static func formatPressure(_ mb: Double?, unit: PressureUnit) -> String {
        guard let mb else { return "—" }
        switch unit {
        case .millibars:
            return String(format: "%.1f mb", mb)
        case .inchesHg:
            return String(format: "%.2f inHg", UnitConversions.millibarsToInchesHg(mb))
        }
    }

    private static func formatRain(_ mm: Double?, unit: RainUnit) -> String {
        guard let mm else { return "—" }
        switch unit {
        case .millimeters:
            return String(format: "%.2f mm", mm)
        case .inches:
            return String(format: "%.2f in", UnitConversions.millimetersToInches(mm))
        }
    }

    private static func formatLightning(strikeAt: Date?, distanceKM: Double?, unit: DistanceUnit, now: Date) -> String {
        guard let strikeAt, let distanceKM else { return "—" }
        let dist: String
        switch unit {
        case .kilometers:
            dist = String(format: "%.0f km", distanceKM)
        case .miles:
            dist = String(format: "%.1f mi", UnitConversions.kilometersToMiles(distanceKM))
        }
        let ago = timeAgo(since: strikeAt, now: now)
        return "\(ago), \(dist)"
    }

    private static func timeAgo(since: Date, now: Date) -> String {
        let s = Int(now.timeIntervalSince(since))
        if s < 5 { return "just now" }
        if s < 60 { return "\(s) s ago" }
        let m = s / 60
        if m < 60 { return "\(m) m ago" }
        return "\(m / 60) h ago"
    }

    private static func compass(_ degrees: Double) -> String {
        let dirs = ["N", "NE", "E", "SE", "S", "SW", "W", "NW"]
        let idx = Int((degrees + 22.5) / 45.0) % 8
        return "\(dirs[idx]) (\(Int(degrees))°)"
    }
}