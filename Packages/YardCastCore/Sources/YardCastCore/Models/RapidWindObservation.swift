import Foundation

public struct RapidWindObservation: Sendable, Equatable {
    public let timeEpoch: TimeInterval
    public let windSpeedMPS: Double
    public let windDirectionDegrees: Double

    public init(timeEpoch: TimeInterval, windSpeedMPS: Double, windDirectionDegrees: Double) {
        self.timeEpoch = timeEpoch
        self.windSpeedMPS = windSpeedMPS
        self.windDirectionDegrees = windDirectionDegrees
    }
}