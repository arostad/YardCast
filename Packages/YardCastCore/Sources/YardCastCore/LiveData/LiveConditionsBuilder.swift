import Foundation

public enum LiveConditionsBuilder: Sendable {
    public static func fromUDP(
        obs: UDPObsSTObservation,
        source: DataSource = .local,
        pressureTrend: PressureTrend = .unknown
    ) -> LiveConditions {
        let rh = obs.relativeHumidityPercent
        let temp = obs.airTemperatureC
        let feels = MeteorologyHelpers.feelsLikeCelsius(
            temperatureC: temp,
            relativeHumidityPercent: rh,
            windAvgMPS: obs.windAvgMPS
        )
        let dew = MeteorologyHelpers.dewPointCelsius(temperatureC: temp, relativeHumidityPercent: rh)
        return LiveConditions(
            source: source,
            updatedAt: Date(timeIntervalSince1970: obs.timeEpoch),
            airTemperatureC: temp,
            feelsLikeC: feels,
            relativeHumidityPercent: rh,
            dewPointC: dew,
            windAvgMPS: obs.windAvgMPS,
            windGustMPS: obs.windGustMPS,
            windDirectionDegrees: obs.windDirectionDegrees,
            stationPressureMB: obs.stationPressureMB,
            pressureTrend: pressureTrend,
            rainTodayMM: obs.rainPreviousMinuteMM,
            uvIndex: obs.uvIndex,
            solarRadiation: obs.solarRadiation,
            batteryVolts: obs.batteryVolts
        )
    }

    public static func applyRapidWind(_ wind: RapidWindObservation, to conditions: inout LiveConditions) {
        conditions.rapidWindMPS = wind.windSpeedMPS
        conditions.rapidWindDirectionDegrees = wind.windDirectionDegrees
        conditions.rapidWindUpdatedAt = Date(timeIntervalSince1970: wind.timeEpoch)
    }

    public static func applyStrike(_ strike: StrikeEvent, to conditions: inout LiveConditions) {
        conditions.lastLightningStrikeAt = Date(timeIntervalSince1970: strike.timeEpoch)
        conditions.lastLightningDistanceKM = strike.distanceKM
    }

    public static func fromAPI(
        obs: APIObsSTObservation,
        source: DataSource = .cloud,
        pressureTrend: PressureTrend = .unknown
    ) -> LiveConditions {
        let rh = obs.relativeHumidityPercent
        let temp = obs.airTemperatureC
        let feels = MeteorologyHelpers.feelsLikeCelsius(
            temperatureC: temp,
            relativeHumidityPercent: rh,
            windAvgMPS: obs.windAvgMPS
        )
        let dew = MeteorologyHelpers.dewPointCelsius(temperatureC: temp, relativeHumidityPercent: rh)
        return LiveConditions(
            source: source,
            updatedAt: Date(timeIntervalSince1970: obs.timeEpoch),
            airTemperatureC: temp,
            feelsLikeC: feels,
            relativeHumidityPercent: rh,
            dewPointC: dew,
            windAvgMPS: obs.windAvgMPS,
            windGustMPS: obs.windGustMPS,
            windDirectionDegrees: obs.windDirectionDegrees,
            stationPressureMB: obs.stationPressureMB,
            pressureTrend: pressureTrend,
            rainTodayMM: obs.localDailyRainAccumulationMM,
            uvIndex: obs.uvIndex,
            solarRadiation: obs.solarRadiation,
            batteryVolts: obs.batteryVolts
        )
    }
}