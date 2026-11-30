import Foundation

public enum TempestUDPParser: Sendable {
    public static func parse(data: Data) throws -> TempestUDPMessage {
        let object = try JSONSerialization.jsonObject(with: data)
        guard let dict = object as? [String: Any], let type = dict["type"] as? String else {
            throw TempestParseError.missingField("type")
        }
        switch type {
        case TempestMessageType.obsST.rawValue:
            return .obsST(try parseObsST(dict))
        case TempestMessageType.rapidWind.rawValue:
            return .rapidWind(try parseRapidWind(dict))
        case TempestMessageType.evtStrike.rawValue:
            return .evtStrike(try parseStrike(dict))
        case TempestMessageType.evtPrecip.rawValue:
            return .evtPrecip(try parsePrecip(dict))
        case TempestMessageType.hubStatus.rawValue:
            return .hubStatus(try parseHubStatus(dict))
        case TempestMessageType.deviceStatus.rawValue:
            return .deviceStatus(try parseDeviceStatus(dict))
        default:
            throw TempestParseError.unsupportedMessageType(type)
        }
    }

    public enum TempestUDPMessage: Sendable, Equatable {
        case obsST(UDPObsSTObservation)
        case rapidWind(RapidWindObservation)
        case evtStrike(StrikeEvent)
        case evtPrecip(PrecipStartEvent)
        case hubStatus(HubStatusMessage)
        case deviceStatus(DeviceStatusMessage)
    }

    static func parseObsST(_ dict: [String: Any]) throws -> UDPObsSTObservation {
        guard let obs = dict["obs"] as? [Any] else { throw TempestParseError.missingField("obs") }
        let row = try JSONValue.observationRow(from: obs)
        guard row.count >= 18 else {
            throw TempestParseError.insufficientFields(expected: 18, actual: row.count)
        }
        return UDPObsSTObservation(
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
            rainPreviousMinuteMM: try JSONValue.double(at: 12, in: row, field: "rainPreviousMinuteMM"),
            precipitationType: try JSONValue.int(at: 13, in: row, field: "precipitationType"),
            lightningStrikeAvgDistanceKM: try JSONValue.double(at: 14, in: row, field: "lightningStrikeAvgDistanceKM"),
            lightningStrikeCount: try JSONValue.double(at: 15, in: row, field: "lightningStrikeCount"),
            batteryVolts: try JSONValue.double(at: 16, in: row, field: "batteryVolts"),
            reportIntervalMinutes: try JSONValue.double(at: 17, in: row, field: "reportIntervalMinutes")
        )
    }

    static func parseRapidWind(_ dict: [String: Any]) throws -> RapidWindObservation {
        guard let ob = dict["ob"] as? [Any], ob.count >= 3 else {
            throw TempestParseError.missingField("ob")
        }
        let row = ob.map { JSONValue.Raw($0) }
        return RapidWindObservation(
            timeEpoch: try JSONValue.double(at: 0, in: row, field: "timeEpoch"),
            windSpeedMPS: try JSONValue.double(at: 1, in: row, field: "windSpeedMPS"),
            windDirectionDegrees: try JSONValue.double(at: 2, in: row, field: "windDirectionDegrees")
        )
    }

    static func parseStrike(_ dict: [String: Any]) throws -> StrikeEvent {
        guard let evt = dict["evt"] as? [Any], evt.count >= 3 else {
            throw TempestParseError.missingField("evt")
        }
        let row = evt.map { JSONValue.Raw($0) }
        return StrikeEvent(
            timeEpoch: try JSONValue.double(at: 0, in: row, field: "timeEpoch"),
            distanceKM: try JSONValue.double(at: 1, in: row, field: "distanceKM"),
            energy: try JSONValue.double(at: 2, in: row, field: "energy")
        )
    }

    static func parsePrecip(_ dict: [String: Any]) throws -> PrecipStartEvent {
        guard let evt = dict["evt"] as? [Any], let first = evt.first else {
            throw TempestParseError.missingField("evt")
        }
        let row = [JSONValue.Raw(first)]
        return PrecipStartEvent(timeEpoch: try JSONValue.double(at: 0, in: row, field: "timeEpoch"))
    }

    static func parseHubStatus(_ dict: [String: Any]) throws -> HubStatusMessage {
        guard let firmware = dict["firmware_revision"] else {
            throw TempestParseError.missingField("firmware_revision")
        }
        let firmwareString: String
        if let string = firmware as? String {
            firmwareString = string
        } else if let number = firmware as? NSNumber {
            firmwareString = number.stringValue
        } else {
            throw TempestParseError.wrongType("firmware_revision")
        }

        guard let radio = dict["radio_stats"] as? [Any], radio.count >= 5 else {
            throw TempestParseError.missingField("radio_stats")
        }
        let radioRow = radio.map { JSONValue.Raw($0) }

        let resetRaw = (dict["reset_flags"] as? String) ?? ""
        let resetFlags = resetRaw.split(separator: ",").map { String($0).trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }

        return HubStatusMessage(
            firmwareRevision: firmwareString,
            uptimeSeconds: try intField("uptime", in: dict),
            rssi: try intField("rssi", in: dict),
            timestamp: try doubleField("timestamp", in: dict),
            resetFlags: resetFlags,
            sequence: try intField("seq", in: dict),
            radioStats: HubStatusMessage.RadioStats(
                version: try JSONValue.int(at: 0, in: radioRow, field: "radioStats.version"),
                rebootCount: try JSONValue.int(at: 1, in: radioRow, field: "radioStats.rebootCount"),
                i2cBusErrorCount: try JSONValue.int(at: 2, in: radioRow, field: "radioStats.i2cBusErrorCount"),
                radioStatus: try JSONValue.int(at: 3, in: radioRow, field: "radioStats.radioStatus"),
                radioNetworkID: try JSONValue.int(at: 4, in: radioRow, field: "radioStats.radioNetworkID")
            )
        )
    }

    static func parseDeviceStatus(_ dict: [String: Any]) throws -> DeviceStatusMessage {
        DeviceStatusMessage(
            timestamp: try doubleField("timestamp", in: dict),
            uptimeSeconds: try intField("uptime", in: dict),
            voltage: try doubleField("voltage", in: dict),
            firmwareRevision: try intField("firmware_revision", in: dict),
            rssi: try intField("rssi", in: dict),
            hubRSSI: try intField("hub_rssi", in: dict),
            sensorStatus: try intField("sensor_status", in: dict),
            debugEnabled: try intField("debug", in: dict) != 0
        )
    }

    private static func doubleField(_ key: String, in dict: [String: Any]) throws -> Double {
        guard let value = dict[key] else { throw TempestParseError.missingField(key) }
        if let number = value as? Double { return number }
        if let number = value as? Int { return Double(number) }
        if let number = value as? NSNumber { return number.doubleValue }
        throw TempestParseError.wrongType(key)
    }

    private static func intField(_ key: String, in dict: [String: Any]) throws -> Int {
        try Int(doubleField(key, in: dict))
    }
}