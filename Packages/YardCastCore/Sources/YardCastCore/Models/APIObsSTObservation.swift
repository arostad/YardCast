import Foundation

/// REST/WebSocket `obs_st` observation row (22 fields, indices 0…21 per WeatherFlow WS reference).
public struct APIObsSTObservation: Sendable, Equatable {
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
    public let rainAccumulatedMM: Double
    public let precipitationType: Int
    public let lightningStrikeAvgDistanceKM: Double
    public let lightningStrikeCount: Double
    public let batteryVolts: Double
    public let reportIntervalMinutes: Double
    public let localDailyRainAccumulationMM: Double
    public let rainAccumulatedFinalMM: Double?
    public let localDailyRainAccumulationFinalMM: Double?
    public let precipitationAnalysisType: Int?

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
        rainAccumulatedMM: Double,
        precipitationType: Int,
        lightningStrikeAvgDistanceKM: Double,
        lightningStrikeCount: Double,
        batteryVolts: Double,
        reportIntervalMinutes: Double,
        localDailyRainAccumulationMM: Double,
        rainAccumulatedFinalMM: Double?,
        localDailyRainAccumulationFinalMM: Double?,
        precipitationAnalysisType: Int?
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
        self.rainAccumulatedMM = rainAccumulatedMM
        self.precipitationType = precipitationType
        self.lightningStrikeAvgDistanceKM = lightningStrikeAvgDistanceKM
        self.lightningStrikeCount = lightningStrikeCount
        self.batteryVolts = batteryVolts
        self.reportIntervalMinutes = reportIntervalMinutes
        self.localDailyRainAccumulationMM = localDailyRainAccumulationMM
        self.rainAccumulatedFinalMM = rainAccumulatedFinalMM
        self.localDailyRainAccumulationFinalMM = localDailyRainAccumulationFinalMM
        self.precipitationAnalysisType = precipitationAnalysisType
    }
}