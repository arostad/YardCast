import Foundation

public enum TempestAPIParser: Sendable {
    public static func parseObsST(data: Data) throws -> APIObsSTObservation {
        let object = try JSONSerialization.jsonObject(with: data)
        guard let dict = object as? [String: Any] else {
            throw TempestParseError.missingField("root")
        }
        return try parseObsST(dict)
    }

    public static func parseRapidWind(data: Data) throws -> RapidWindObservation {
        let object = try JSONSerialization.jsonObject(with: data)
        guard let dict = object as? [String: Any] else {
            throw TempestParseError.missingField("root")
        }
        return try TempestUDPParser.parseRapidWind(dict)
    }

    public static func parseStrike(data: Data) throws -> StrikeEvent {
        let object = try JSONSerialization.jsonObject(with: data)
        guard let dict = object as? [String: Any] else {
            throw TempestParseError.missingField("root")
        }
        return try TempestUDPParser.parseStrike(dict)
    }

    public static func parsePrecip(data: Data) throws -> PrecipStartEvent {
        let object = try JSONSerialization.jsonObject(with: data)
        guard let dict = object as? [String: Any] else {
            throw TempestParseError.missingField("root")
        }
        return try TempestUDPParser.parsePrecip(dict)
    }

    public static func parseObsSTDictionary(_ dict: [String: Any]) throws -> APIObsSTObservation {
        try parseObsST(dict)
    }

    static func parseObsST(_ dict: [String: Any]) throws -> APIObsSTObservation {
        guard let obs = dict["obs"] as? [Any] else { throw TempestParseError.missingField("obs") }
        let row = try JSONValue.observationRow(from: obs)
        guard row.count >= 19 else {
            throw TempestParseError.insufficientFields(expected: 19, actual: row.count)
        }
        return APIObsSTObservation(
            timeEpoch: try JSONValue.double(at: 0, in: row, field: "timeEpoch"),
            windLullMPS: try JSONValue.double(at: 1, in: row, field: "windLullMPS"),
            windAvgMPS: try JSONValue.double(at: 2, in: row, field: "windAvgMPS"),
            windGustMPS: try JSONValue.double(at: 3, in: row, field: "windGustMPS"),
            windDirectionDegrees: try JSONValue.double(at: 4, in: row, field: "windDirectionDegrees"),
            windSampleIntervalSeconds: try JSONValue.double(at: 5, in: row, field: "windSampleIntervalSeconds"),
            stationPressureMB: try JSONValue.double(at: 6, in: row, field: "stationPressureMB"),
            airTemperatureC: try JSONValue.double(at: 7, in: row, field: "airTemperatureC"),
            relativeHumidityPercent: try JSONValue.double(at: 8, in: row, field: "relativeHumidityPercent"),
            illuminanceLux: try JSONValue.double(at: 9, in: row, field: "illuminanceLux"),
            uvIndex: try JSONValue.double(at: 10, in: row, field: "uvIndex"),
            solarRadiation: try JSONValue.double(at: 11, in: row, field: "solarRadiation"),
            rainAccumulatedMM: try JSONValue.double(at: 12, in: row, field: "rainAccumulatedMM"),
            precipitationType: try JSONValue.int(at: 13, in: row, field: "precipitationType"),
            lightningStrikeAvgDistanceKM: try JSONValue.double(at: 14, in: row, field: "lightningStrikeAvgDistanceKM"),
            lightningStrikeCount: try JSONValue.double(at: 15, in: row, field: "lightningStrikeCount"),
            batteryVolts: try JSONValue.double(at: 16, in: row, field: "batteryVolts"),
            reportIntervalMinutes: try JSONValue.double(at: 17, in: row, field: "reportIntervalMinutes"),
            localDailyRainAccumulationMM: try JSONValue.double(at: 18, in: row, field: "localDailyRainAccumulationMM"),
            rainAccumulatedFinalMM: JSONValue.optionalDouble(at: 19, in: row),
            localDailyRainAccumulationFinalMM: JSONValue.optionalDouble(at: 20, in: row),
            precipitationAnalysisType: row.count > 21 ? JSONValue.optionalDouble(at: 21, in: row).map { Int($0) } : nil
        )
    }
}