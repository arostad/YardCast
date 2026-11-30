import Testing
@testable import YardCastCore

@Suite("Unit conversions")
struct UnitConversionTests {
  @Test func temperature() {
    #expect(UnitConversions.celsiusToFahrenheit(0) == 32)
    #expect(UnitConversions.celsiusToFahrenheit(100) == 212)
    #expect(UnitConversions.celsiusToFahrenheit(28.8) == 83.84, accuracy: 0.001)
  }

  @Test func windSpeed() {
    #expect(UnitConversions.metersPerSecondToMilesPerHour(1) == 2.2369362921, accuracy: 0.0001)
    #expect(UnitConversions.metersPerSecondToKnots(1) == 1.9438444924, accuracy: 0.0001)
    #expect(UnitConversions.metersPerSecondToKilometersPerHour(1) == 3.6)
  }

  @Test func pressureLengthDistance() {
    #expect(UnitConversions.millibarsToInchesHg(1013.25) == 29.92115225, accuracy: 0.0001)
    #expect(UnitConversions.millimetersToInches(25.4) == 1, accuracy: 0.0001)
    #expect(UnitConversions.kilometersToMiles(1) == 0.6213711922, accuracy: 0.0001)
  }
}