import Foundation

public struct StrikeEvent: Sendable, Equatable {
    public let timeEpoch: TimeInterval
    public let distanceKM: Double
    public let energy: Double

    public init(timeEpoch: TimeInterval, distanceKM: Double, energy: Double) {
        self.timeEpoch = timeEpoch
        self.distanceKM = distanceKM
        self.energy = energy
    }
}