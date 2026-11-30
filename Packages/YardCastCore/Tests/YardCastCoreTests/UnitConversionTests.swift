import Foundation
import Testing
@testable import YardCastCore

@Suite("Unit conversions")
struct UnitConversionTests {
    @Test func temperature() {
        #expect(UnitConversions.celsiusToFahrenheit(0) == 32)
        #expect(UnitConversions.celsiusToFahrenheit(100) == 212)
        let fahrenheit = UnitConversions.celsiusToFahrenheit(28.8)
        #expect(abs(fahrenheit - 83.84) < 0.001)
    }

    @Test func windSpeed() {
        #expect(abs(UnitConversions.metersPerSecondToMilesPerHour(1) - 2.2369362921) < 0.0001)
        #expect(abs(UnitConversions.metersPerSecondToKnots(1) - 1.9438444924) < 0.0001)
        #expect(UnitConversions.metersPerSecondToKilometersPerHour(1) == 3.6)
    }

    @Test func pressureLengthDistance() {
        #expect(abs(UnitConversions.millibarsToInchesHg(1013.25) - 29.92115225) < 0.0001)
        #expect(abs(UnitConversions.millimetersToInches(25.4) - 1) < 0.0001)
        #expect(abs(UnitConversions.kilometersToMiles(1) - 0.6213711922) < 0.0001)
    }
}