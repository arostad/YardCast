import Foundation
import Testing
@testable import YardCastCore

@Test func parseStationsDocFixture() throws {
    let data = try loadFixture("api_stations_doc_example.json")
    let response = try TempestStationsParser.parse(data: data)
    #expect(response.stations.count == 1)
    let station = try #require(response.stations.first)
    #expect(station.stationID == 12345)
    #expect(station.devices.count == 2)
    let mapping = SerialDeviceMapper.buildIndex(from: response)
  #expect(mapping["ST-DOCEXAMPLE"]?.deviceID == 222)
    #expect(mapping["ST-DOCEXAMPLE"]?.stationID == 12345)
    #expect(mapping["ST-DOCEXAMPLE"]?.hubSerial == "HB-DOCEXAMPLE")
}

private func loadFixture(_ name: String) throws -> Data {
    let base = name.replacingOccurrences(of: ".json", with: "")
    let url = Bundle.module.url(forResource: base, withExtension: "json")!
    return try Data(contentsOf: url)
}