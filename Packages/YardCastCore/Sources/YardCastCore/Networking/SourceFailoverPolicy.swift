import Foundation

/// Picks local vs cloud live source based on connection mode and LAN packet freshness.
public struct SourceFailoverPolicy: Sendable {
    public static let defaultUDPSilenceInterval: TimeInterval = 60

    public let udpSilenceInterval: TimeInterval

    public init(udpSilenceInterval: TimeInterval = SourceFailoverPolicy.defaultUDPSilenceInterval) {
        self.udpSilenceInterval = udpSilenceInterval
    }

    public func activeSource(
        mode: ConnectionMode,
        now: Date,
        lastUDPPacketAt: Date?,
        cloudAvailable: Bool
    ) -> DataSource? {
        switch mode {
        case .localOnly:
            guard lastUDPPacketAt != nil else { return nil }
            return .local
        case .cloudOnly:
            return cloudAvailable ? .cloud : nil
        case .automatic:
            if let lastUDP = lastUDPPacketAt, now.timeIntervalSince(lastUDP) <= udpSilenceInterval {
                return .local
            }
            return cloudAvailable ? .cloud : (lastUDPPacketAt != nil ? .local : nil)
        }
    }
}