import Foundation

/// Tempest UDP `obs_st` observation row (18 fields, indices 0…17 per WeatherFlow UDP v171).
public struct UDPObsSTObservation: Sendable, Equatable {
    public let timeEpoch: TimeInterval
    public let windLullMPS: Double
    public let windAvgMPS: Double
    public let windGustMPS: Double
    public let windDirectionDegrees: Double
    public let windSampleIntervalSeconds: Double
    public let stationPressureMB: Double
    public let airTemperatureC: Double
    public let relativeHumidityPercent: Double
    public let illuminanceLux: Double
    public let uvIndex: Double
    public let solarRadiation: Double
    public let rainPreviousMinuteMM: Double
    public let precipitationType: Int
    public let lightningStrikeAvgDistanceKM: Double
    public let lightningStrikeCount: Double
    public let batteryVolts: Double
    public let reportIntervalMinutes: Double

    public init(
        timeEpoch: TimeInterval,
        windLullMPS: Double,
        windAvgMPS: Double,
        windGustMPS: Double,
        windDirectionDegrees: Double,
        windSampleIntervalSeconds: Double,
        stationPressureMB: Double,
        airTemperatureC: Double,
        relativeHumidityPercent: Double,
        illuminanceLux: Double,
        uvIndex: Double,
        solarRadiation: Double,
        rainPreviousMinuteMM: Double,
        precipitationType: Int,
        lightningStrikeAvgDistanceKM: Double,
        lightningStrikeCount: Double,
        batteryVolts: Double,
        reportIntervalMinutes: Double
    ) {
        self.timeEpoch = timeEpoch
        self.windLullMPS = windLullMPS
        self.windAvgMPS = windAvgMPS
        self.windGustMPS = windGustMPS
        self.windDirectionDegrees = windDirectionDegrees
        self.windSampleIntervalSeconds = windSampleIntervalSeconds
        self.stationPressureMB = stationPressureMB
        self.airTemperatureC = airTemperatureC
        self.relativeHumidityPercent = relativeHumidityPercent
        self.illuminanceLux = illuminanceLux
        self.uvIndex = uvIndex
        self.solarRadiation = solarRadiation
        self.rainPreviousMinuteMM = rainPreviousMinuteMM
        self.precipitationType = precipitationType
        self.lightningStrikeAvgDistanceKM = lightningStrikeAvgDistanceKM
        self.lightningStrikeCount = lightningStrikeCount
        self.batteryVolts = batteryVolts
        self.reportIntervalMinutes = reportIntervalMinutes
    }
}