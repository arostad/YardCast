import Foundation

public enum TempestStationsParser: Sendable {
    public static func parse(data: Data) throws -> TempestStationsResponse {
        let object = try JSONSerialization.jsonObject(with: data)
        guard let dict = object as? [String: Any] else {
            throw TempestParseError.missingField("root")
        }
        guard let stations = dict["stations"] as? [[String: Any]] else {
            throw TempestParseError.missingField("stations")
        }
        return TempestStationsResponse(stations: try stations.map(parseStation))
    }

    static func parseStation(_ dict: [String: Any]) throws -> TempestStation {
        guard let stationID = dict["station_id"] as? Int ?? (dict["station_id"] as? NSNumber)?.intValue else {
            throw TempestParseError.missingField("station_id")
        }
        let name = (dict["name"] as? String) ?? (dict["public_name"] as? String) ?? "Unnamed station"
        let latitude = doubleOrNil(dict["latitude"])
        let longitude = doubleOrNil(dict["longitude"])
        let devicesRaw = (dict["devices"] as? [[String: Any]]) ?? []
        let devices = try devicesRaw.map(parseDevice)
        return TempestStation(
            stationID: stationID,
            name: name,
            latitude: latitude,
            longitude: longitude,
            devices: devices
        )
    }

    static func parseDevice(_ dict: [String: Any]) throws -> TempestDevice {
        guard let deviceID = dict["device_id"] as? Int ?? (dict["device_id"] as? NSNumber)?.intValue else {
            throw TempestParseError.missingField("device_id")
        }
        let deviceType = (dict["device_type"] as? String) ?? (dict["device_meta"] as? [String: Any])?["device_type"] as? String ?? "unknown"
        guard let serial = dict["serial_number"] as? String else {
            throw TempestParseError.missingField("serial_number")
        }
        let firmware: String?
        if let f = dict["firmware_revision"] as? String {
            firmware = f
        } else if let f = dict["firmware_revision"] as? NSNumber {
            firmware = f.stringValue
        } else {
            firmware = nil
        }
        return TempestDevice(
            deviceID: deviceID,
            deviceType: deviceType,
            serialNumber: serial,
            firmwareRevision: firmware
        )
    }

    private static func doubleOrNil(_ value: Any?) -> Double? {
        switch value {
        case let v as Double: return v
        case let v as Int: return Double(v)
        case let v as NSNumber: return v.doubleValue
        default: return nil
        }
    }
}