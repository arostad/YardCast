import Foundation

public struct PrecipStartEvent: Sendable, Equatable {
    public let timeEpoch: TimeInterval

    public init(timeEpoch: TimeInterval) {
        self.timeEpoch = timeEpoch
    }
}