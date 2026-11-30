import Foundation

public struct DeviceStatusMessage: Sendable, Equatable {
    public let timestamp: TimeInterval
    public let uptimeSeconds: Int
    public let voltage: Double
    public let firmwareRevision: Int
    public let rssi: Int
    public let hubRSSI: Int
    public let sensorStatus: Int
    public let debugEnabled: Bool

    public init(
        timestamp: TimeInterval,
        uptimeSeconds: Int,
        voltage: Double,
        firmwareRevision: Int,
        rssi: Int,
        hubRSSI: Int,
        sensorStatus: Int,
        debugEnabled: Bool
    ) {
        self.timestamp = timestamp
        self.uptimeSeconds = uptimeSeconds
        self.voltage = voltage
        self.firmwareRevision = firmwareRevision
        self.rssi = rssi
        self.hubRSSI = hubRSSI
        self.sensorStatus = sensorStatus
        self.debugEnabled = debugEnabled
    }
}