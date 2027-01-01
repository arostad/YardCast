import Foundation

public enum TempestWebSocketMessage: Sendable, Equatable {
    case obsST(APIObsSTObservation)
    case rapidWind(RapidWindObservation)
    case strike(StrikeEvent)
    case precip(PrecipStartEvent)
    case ack
    case unknown(type: String)
}

public enum TempestWebSocketMessageRouter: Sendable {
    public static func route(data: Data) throws -> TempestWebSocketMessage {
        let object = try JSONSerialization.jsonObject(with: data)
        guard let dict = object as? [String: Any], let type = dict["type"] as? String else {
            throw TempestParseError.missingField("type")
        }
        switch type {
        case "obs_st":
            return .obsST(try TempestAPIParser.parseObsSTDictionary(dict))
        case "rapid_wind":
            return .rapidWind(try TempestAPIParser.parseRapidWind(data: data))
        case "evt_strike":
            return .strike(try TempestAPIParser.parseStrike(data: data))
        case "evt_precip":
            return .precip(try TempestAPIParser.parsePrecip(data: data))
        case "ack":
            return .ack
        default:
            return .unknown(type: type)
        }
    }
}