import Foundation

public enum ConnectionMode: String, Sendable, CaseIterable, Codable {
    case automatic
    case localOnly
    case cloudOnly
}

public enum DataSource: String, Sendable, Equatable {
    case local
    case cloud
    case demo
}

public enum UnitSystem: String, Sendable, CaseIterable, Codable {
    case imperial
    case metric
    case custom
}

/// Per-quantity overrides used when `UnitSystem.custom` is selected.
public struct UnitPreferences: Sendable, Equatable, Codable {
    public var temperature: TemperatureUnit
    public var wind: WindUnit
    public var pressure: PressureUnit
    public var rain: RainUnit
    public var distance: DistanceUnit

    public init(
        temperature: TemperatureUnit = .fahrenheit,
        wind: WindUnit = .milesPerHour,
        pressure: PressureUnit = .inchesHg,
        rain: RainUnit = .inches,
        distance: DistanceUnit = .miles
    ) {
        self.temperature = temperature
        self.wind = wind
        self.pressure = pressure
        self.rain = rain
        self.distance = distance
    }

    public static let imperialDefaults = UnitPreferences(
        temperature: .fahrenheit,
        wind: .milesPerHour,
        pressure: .inchesHg,
        rain: .inches,
        distance: .miles
    )

    public static let metricDefaults = UnitPreferences(
        temperature: .celsius,
        wind: .metersPerSecond,
        pressure: .millibars,
        rain: .millimeters,
        distance: .kilometers
    )
}

public enum TemperatureUnit: String, Sendable, Codable {
    case celsius
    case fahrenheit
}

public enum WindUnit: String, Sendable, Codable {
    case metersPerSecond
    case milesPerHour
    case kilometersPerHour
    case knots
}

public enum PressureUnit: String, Sendable, Codable {
    case millibars
    case inchesHg
}

public enum RainUnit: String, Sendable, Codable {
    case millimeters
    case inches
}

public enum DistanceUnit: String, Sendable, Codable {
    case kilometers
    case miles
}