import Foundation

public struct HubStatusMessage: Sendable, Equatable {
    public let firmwareRevision: String
    public let uptimeSeconds: Int
    public let rssi: Int
    public let timestamp: TimeInterval
    public let resetFlags: [String]
    public let sequence: Int
    public let radioStats: RadioStats

    public struct RadioStats: Sendable, Equatable {
        public let version: Int
        public let rebootCount: Int
        public let i2cBusErrorCount: Int
        public let radioStatus: Int
        public let radioNetworkID: Int

        public init(version: Int, rebootCount: Int, i2cBusErrorCount: Int, radioStatus: Int, radioNetworkID: Int) {
            self.version = version
            self.rebootCount = rebootCount
            self.i2cBusErrorCount = i2cBusErrorCount
            self.radioStatus = radioStatus
            self.radioNetworkID = radioNetworkID
        }
    }

    public init(
        firmwareRevision: String,
        uptimeSeconds: Int,
        rssi: Int,
        timestamp: TimeInterval,
        resetFlags: [String],
        sequence: Int,
        radioStats: RadioStats
    ) {
        self.firmwareRevision = firmwareRevision
        self.uptimeSeconds = uptimeSeconds
        self.rssi = rssi
        self.timestamp = timestamp
        self.resetFlags = resetFlags
        self.sequence = sequence
        self.radioStats = radioStats
    }
}