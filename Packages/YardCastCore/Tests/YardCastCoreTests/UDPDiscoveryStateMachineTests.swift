import Foundation
import Testing
@testable import YardCastCore

@Test func udpDiscoveryRecordsHubAndDevice() throws {
    let hubJSON = try loadFixture("udp_hub_status_doc_example.json")
    let obsJSON = try loadFixture("udp_obs_st_doc_example.json")
    let t0 = Date(timeIntervalSince1970: 1_700_000_000)
    var machine = UDPDiscoveryStateMachine()
    _ = machine.ingest(data: hubJSON, receivedAt: t0)
    let env = machine.ingest(data: obsJSON, receivedAt: t0.addingTimeInterval(5))
    #expect(env?.messageType == "obs_st")
    #expect(env?.deviceSerial == "ST-DOCEXAMPLE")
    let hubs = machine.discoveredHubs
    #expect(hubs.count == 1)
    #expect(hubs[0].hubSerial == "HB-DOCEXAMPLE")
    #expect(hubs[0].deviceSerials.contains("ST-DOCEXAMPLE"))
}

@Test func sourceFailoverPrefersLocalWhileFresh() {
    let policy = SourceFailoverPolicy(udpSilenceInterval: 60)
    let now = Date(timeIntervalSince1970: 2_000_000)
    let udp = now.addingTimeInterval(-30)
    let source = policy.activeSource(mode: .automatic, now: now, lastUDPPacketAt: udp, cloudAvailable: true)
    #expect(source == .local)
}

@Test func sourceFailoverFallsBackAfterSilence() {
    let policy = SourceFailoverPolicy(udpSilenceInterval: 60)
    let now = Date(timeIntervalSince1970: 2_000_000)
    let udp = now.addingTimeInterval(-90)
    let source = policy.activeSource(mode: .automatic, now: now, lastUDPPacketAt: udp, cloudAvailable: true)
    #expect(source == .cloud)
}

private func loadFixture(_ name: String) throws -> Data {
    let url = Bundle.module.url(forResource: name.replacingOccurrences(of: ".json", with: ""), withExtension: "json")!
    return try Data(contentsOf: url)
}