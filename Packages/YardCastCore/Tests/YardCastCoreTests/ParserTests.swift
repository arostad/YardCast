import Foundation
import Testing
@testable import YardCastCore

private enum FixtureError: Error {
    case missing(String)
}

@Suite("Tempest parsers (doc example fixtures)")
struct ParserTests {
    private func fixtureData(_ name: String) throws -> Data {
        let url =
            Bundle.module.url(forResource: name, withExtension: "json", subdirectory: "Fixtures")
            ?? Bundle.module.url(forResource: name, withExtension: "json")
        guard let url else {
            throw FixtureError.missing(name)
        }
        return try Data(contentsOf: url)
    }

    @Test func parsesUDP_obs_st() throws {
        let data = try fixtureData("udp_obs_st_doc_example")
        let message = try TempestUDPParser.parse(data: data)
        guard case let .obsST(obs) = message else {
            Issue.record("Expected obs_st")
            return
        }
        #expect(obs.timeEpoch == 1_588_948_614)
        #expect(obs.windAvgMPS == 0.22)
        #expect(obs.stationPressureMB == 1017.57)
        #expect(obs.airTemperatureC == 22.37)
        #expect(obs.reportIntervalMinutes == 1)
    }

    @Test func parsesAPI_obs_st_withExtensionFields() throws {
        let data = try fixtureData("api_obs_st_doc_example")
        let obs = try TempestAPIParser.parseObsST(data: data)
        #expect(obs.timeEpoch == 1_603_481_377)
        #expect(obs.windGustMPS == 0.54)
        #expect(abs(obs.localDailyRainAccumulationMM - 0.07615) < 0.0001)
        #expect(obs.rainAccumulatedFinalMM == nil)
        #expect(obs.precipitationAnalysisType == 0)
    }

    @Test func udpAndAPI_obs_st_areNotIdenticalShapes() throws {
        let udpData = try fixtureData("udp_obs_st_doc_example")
        let apiData = try fixtureData("api_obs_st_doc_example")
        guard case let .obsST(udp) = try TempestUDPParser.parse(data: udpData) else {
            Issue.record("Expected UDP obs")
            return
        }
        let api = try TempestAPIParser.parseObsST(data: apiData)
        #expect(udp.rainPreviousMinuteMM == 0)
        #expect(api.rainAccumulatedMM == 0)
        #expect(api.localDailyRainAccumulationMM > 0)
    }

    @Test func parsesRapidWind() throws {
        let data = try fixtureData("udp_rapid_wind_doc_example")
        guard case let .rapidWind(wind) = try TempestUDPParser.parse(data: data) else {
            Issue.record("Expected rapid_wind")
            return
        }
        #expect(wind.windSpeedMPS == 2.3)
        #expect(wind.windDirectionDegrees == 128)
    }

    @Test func parsesStrikeAndPrecipEvents() throws {
        let strikeData = try fixtureData("udp_evt_strike_doc_example")
        guard case let .evtStrike(strike) = try TempestUDPParser.parse(data: strikeData) else {
            Issue.record("Expected evt_strike")
            return
        }
        #expect(strike.distanceKM == 27)
        #expect(strike.energy == 3848)

        let precipData = try fixtureData("udp_evt_precip_doc_example")
        guard case let .evtPrecip(precip) = try TempestUDPParser.parse(data: precipData) else {
            Issue.record("Expected evt_precip")
            return
        }
        #expect(precip.timeEpoch == 1_493_322_445)
    }

    @Test func parsesHubAndDeviceStatus() throws {
        let hubData = try fixtureData("udp_hub_status_doc_example")
        guard case let .hubStatus(hub) = try TempestUDPParser.parse(data: hubData) else {
            Issue.record("Expected hub_status")
            return
        }
        #expect(hub.firmwareRevision == "35")
        #expect(hub.resetFlags == ["BOR", "PIN", "POR"])
        #expect(hub.radioStats.radioStatus == 3)

        let deviceData = try fixtureData("udp_device_status_doc_example")
        guard case let .deviceStatus(device) = try TempestUDPParser.parse(data: deviceData) else {
            Issue.record("Expected device_status")
            return
        }
        #expect(device.voltage == 3.5)
        #expect(device.sensorStatus == 0)
        #expect(device.debugEnabled == false)
    }
}