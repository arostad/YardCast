import Foundation

public struct UDPPacketEnvelope: Sendable, Equatable {
    public let receivedAt: Date
    public let hubSerial: String?
    public let deviceSerial: String?
    public let messageType: String

    public init(receivedAt: Date, hubSerial: String?, deviceSerial: String?, messageType: String) {
        self.receivedAt = receivedAt
        self.hubSerial = hubSerial
        self.deviceSerial = deviceSerial
        self.messageType = messageType
    }
}

/// Tracks LAN hub/sensor discovery from UDP broadcasts (port 50222).
public struct UDPDiscoveryStateMachine: Sendable {
    public static let tempestUDPPort: UInt16 = 50222

    private var hubs: [String: DiscoveredLANHub]

    public init(hubs: [String: DiscoveredLANHub] = [:]) {
        self.hubs = hubs
    }

    public var discoveredHubs: [DiscoveredLANHub] {
        hubs.values.sorted { $0.hubSerial < $1.hubSerial }
    }

    public mutating func ingest(data: Data, receivedAt: Date) -> UDPPacketEnvelope? {
        guard let object = try? JSONSerialization.jsonObject(with: data),
              let dict = object as? [String: Any],
              let type = dict["type"] as? String else {
            return nil
        }
        let hubSN = dict["hub_sn"] as? String
        let deviceSN = dict["serial_number"] as? String

        if type == "hub_status", let hubSerial = deviceSN {
            var hub = hubs[hubSerial] ?? DiscoveredLANHub(hubSerial: hubSerial, lastSeenAt: receivedAt)
            hub.lastSeenAt = receivedAt
            hubs[hubSerial] = hub
        } else if let hubSN {
            var hub = hubs[hubSN] ?? DiscoveredLANHub(hubSerial: hubSN, lastSeenAt: receivedAt)
            hub.lastSeenAt = receivedAt
            hubs[hubSN] = hub
        }

        if let hubSN, let deviceSN, type == "obs_st" || type == "rapid_wind" || type == "device_status" {
            var hub = hubs[hubSN] ?? DiscoveredLANHub(hubSerial: hubSN, lastSeenAt: receivedAt)
            hub.lastSeenAt = receivedAt
            hub.deviceSerials.insert(deviceSN)
            hubs[hubSN] = hub
        }

        return UDPPacketEnvelope(receivedAt: receivedAt, hubSerial: hubSN, deviceSerial: deviceSN, messageType: type)
    }
}