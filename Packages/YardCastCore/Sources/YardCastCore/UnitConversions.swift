import Foundation

/// Unit helpers for Tempest field values (doc units: °C, m/s, mb, mm, km).
public enum UnitConversions: Sendable {
    public static func celsiusToFahrenheit(_ celsius: Double) -> Double {
        (celsius * 9 / 5) + 32
    }

    public static func metersPerSecondToMilesPerHour(_ mps: Double) -> Double {
        mps * 2.2369362921
    }

    public static func metersPerSecondToKnots(_ mps: Double) -> Double {
        mps * 1.9438444924
    }

    public static func metersPerSecondToKilometersPerHour(_ mps: Double) -> Double {
        mps * 3.6
    }

    public static func millibarsToInchesHg(_ mb: Double) -> Double {
        mb * 0.02953
    }

    public static func millimetersToInches(_ mm: Double) -> Double {
        mm * 0.0393700787
    }

    public static func kilometersToMiles(_ km: Double) -> Double {
        km * 0.6213711922
    }
}