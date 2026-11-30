import Foundation

public enum PressureTrend: String, Sendable, Equatable {
    case rising
    case falling
    case steady
    case unknown
}

/// Unified live snapshot for dashboard display, independent of UDP vs API layout.
public struct LiveConditions: Sendable, Equatable {
    public var source: DataSource
    public var updatedAt: Date
    public var airTemperatureC: Double?
    public var feelsLikeC: Double?
    public var relativeHumidityPercent: Double?
    public var dewPointC: Double?
    public var windAvgMPS: Double?
    public var windGustMPS: Double?
    public var windDirectionDegrees: Double?
    public var rapidWindMPS: Double?
    public var rapidWindDirectionDegrees: Double?
    public var rapidWindUpdatedAt: Date?
    public var stationPressureMB: Double?
    public var pressureTrend: PressureTrend
    public var rainTodayMM: Double?
    public var uvIndex: Double?
    public var solarRadiation: Double?
    public var lastLightningStrikeAt: Date?
    public var lastLightningDistanceKM: Double?
    public var batteryVolts: Double?

    public init(
        source: DataSource,
        updatedAt: Date = Date(),
        airTemperatureC: Double? = nil,
        feelsLikeC: Double? = nil,
        relativeHumidityPercent: Double? = nil,
        dewPointC: Double? = nil,
        windAvgMPS: Double? = nil,
        windGustMPS: Double? = nil,
        windDirectionDegrees: Double? = nil,
        rapidWindMPS: Double? = nil,
        rapidWindDirectionDegrees: Double? = nil,
        rapidWindUpdatedAt: Date? = nil,
        stationPressureMB: Double? = nil,
        pressureTrend: PressureTrend = .unknown,
        rainTodayMM: Double? = nil,
        uvIndex: Double? = nil,
        solarRadiation: Double? = nil,
        lastLightningStrikeAt: Date? = nil,
        lastLightningDistanceKM: Double? = nil,
        batteryVolts: Double? = nil
    ) {
        self.source = source
        self.updatedAt = updatedAt
        self.airTemperatureC = airTemperatureC
        self.feelsLikeC = feelsLikeC
        self.relativeHumidityPercent = relativeHumidityPercent
        self.dewPointC = dewPointC
        self.windAvgMPS = windAvgMPS
        self.windGustMPS = windGustMPS
        self.windDirectionDegrees = windDirectionDegrees
        self.rapidWindMPS = rapidWindMPS
        self.rapidWindDirectionDegrees = rapidWindDirectionDegrees
        self.rapidWindUpdatedAt = rapidWindUpdatedAt
        self.stationPressureMB = stationPressureMB
        self.pressureTrend = pressureTrend
        self.rainTodayMM = rainTodayMM
        self.uvIndex = uvIndex
        self.solarRadiation = solarRadiation
        self.lastLightningStrikeAt = lastLightningStrikeAt
        self.lastLightningDistanceKM = lastLightningDistanceKM
        self.batteryVolts = batteryVolts
    }

    public var lastUpdateAge: TimeInterval {
        Date().timeIntervalSince(updatedAt)
    }
}