import Foundation

/// Maps UDP `serial_number` values to Tempest API `device_id` entries using `/stations` metadata.
public enum SerialDeviceMapper: Sendable {
    public struct Mapping: Sendable, Equatable {
        public let deviceSerial: String
        public let deviceID: Int
        public let stationID: Int
        public let hubSerial: String?

        public init(deviceSerial: String, deviceID: Int, stationID: Int, hubSerial: String?) {
            self.deviceSerial = deviceSerial
            self.deviceID = deviceID
            self.stationID = stationID
            self.hubSerial = hubSerial
        }
    }

    public static func buildIndex(from response: TempestStationsResponse) -> [String: Mapping] {
        var index: [String: Mapping] = [:]
        for station in response.stations {
            var hubSerial: String?
            for device in station.devices where isHubDevice(device.deviceType) {
                hubSerial = device.serialNumber
            }
            for device in station.devices where !isHubDevice(device.deviceType) {
                index[device.serialNumber] = Mapping(
                    deviceSerial: device.serialNumber,
                    deviceID: device.deviceID,
                    stationID: station.stationID,
                    hubSerial: hubSerial
                )
            }
        }
        return index
    }

    private static func isHubDevice(_ deviceType: String) -> Bool {
        let t = deviceType.lowercased()
        return t.contains("hub") || t == "hb"
    }

    public static func deviceID(forSerial serial: String, in index: [String: Mapping]) -> Int? {
        index[serial]?.deviceID
    }

    public static func stationID(forSerial serial: String, in index: [String: Mapping]) -> Int? {
        index[serial]?.stationID
    }
}