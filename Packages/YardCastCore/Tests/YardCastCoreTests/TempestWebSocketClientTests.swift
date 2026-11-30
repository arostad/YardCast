import Foundation
import Testing
@testable import YardCastCore

@Test func webSocketClientSendsListenStartsOnConnect() async throws {
    let transport = MockWebSocketTransport()
    let client = TempestWebSocketClient(transport: transport)
    await client.updateCredentials(token: "doc-token", deviceIDs: [222])
    try await Task.sleep(nanoseconds: 100_000_000)
    #expect(transport.connectCount >= 1)
    #expect(transport.sentTexts.count >= 2)
    let combined = transport.sentTexts.joined()
    #expect(combined.contains("listen_start"))
    #expect(combined.contains("listen_rapid_start"))
}

@Test func webSocketMessageRouterObsST() throws {
    let data = try loadFixture("api_obs_st_doc_example.json")
    let message = try TempestWebSocketMessageRouter.route(data: data)
    guard case .obsST(let obs) = message else {
        Issue.record("expected obs_st")
        return
    }
    #expect(obs.airTemperatureC > 0)
}

@Test func webSocketClientReconnectsAfterDisconnect() async throws {
    let transport = MockWebSocketTransport()
    let client = TempestWebSocketClient(transport: transport)
    await client.updateCredentials(token: "doc-token", deviceIDs: [222])
    try await Task.sleep(nanoseconds: 50_000_000)
    transport.simulateDisconnect()
    try await Task.sleep(nanoseconds: 1_200_000_000)
    #expect(transport.connectCount >= 2)
}

private func loadFixture(_ name: String) throws -> Data {
    let base = name.replacingOccurrences(of: ".json", with: "")
    let url = Bundle.module.url(forResource: base, withExtension: "json")!
    return try Data(contentsOf: url)
}