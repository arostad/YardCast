import Foundation

public struct PressureTrendTracker: Sendable {
  private var recentMB: [(Date, Double)]

  public init(recentMB: [(Date, Double)] = []) {
    self.recentMB = recentMB
  }

  public mutating func record(millibars: Double, at date: Date) -> PressureTrend {
    recentMB.append((date, millibars))
    let windowStart = date.addingTimeInterval(-3 * 3600)
    recentMB.removeAll { $0.0 < windowStart }
    guard recentMB.count >= 2 else { return .unknown }
    let oldest = recentMB.first!.1
    let newest = recentMB.last!.1
    let delta = newest - oldest
    if delta > 0.5 { return .rising }
    if delta < -0.5 { return .falling }
    return .steady
  }
}