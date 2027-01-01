import Foundation

/// Stable identity for a physical install site. Tempest station and device IDs can change
/// when hardware is replaced; this record accumulates every ID that belongs to the same place.
public struct YardLocation: Sendable, Identifiable, Equatable, Codable {
    public let id: UUID
    public var displayName: String
    public var tempestStationIDs: Set<Int>
    public var tempestDeviceIDs: Set<Int>
    public var udpDeviceSerials: Set<String>
    public var udpHubSerials: Set<String>

    public init(
        id: UUID = UUID(),
        displayName: String,
        tempestStationIDs: Set<Int> = [],
        tempestDeviceIDs: Set<Int> = [],
        udpDeviceSerials: Set<String> = [],
        udpHubSerials: Set<String> = []
    ) {
        self.id = id
        self.displayName = displayName
        self.tempestStationIDs = tempestStationIDs
        self.tempestDeviceIDs = tempestDeviceIDs
        self.udpDeviceSerials = udpDeviceSerials
        self.udpHubSerials = udpHubSerials
    }

    public mutating func registerTempestStation(_ stationID: Int) {
        tempestStationIDs.insert(stationID)
    }

    public mutating func registerTempestDevice(_ deviceID: Int) {
        tempestDeviceIDs.insert(deviceID)
    }

    public mutating func registerUDPDeviceSerial(_ serial: String) {
        udpDeviceSerials.insert(serial)
    }

    public mutating func registerUDPHubSerial(_ serial: String) {
        udpHubSerials.insert(serial)
    }
}