import Testing
@testable import YardCastCore

@Test func inMemoryTokenStoreRoundTrip() throws {
    let store = InMemorySecureTokenStore()
    try store.saveToken("example-token")
    #expect(try store.loadToken() == "example-token")
    try store.saveToken(nil)
    #expect(try store.loadToken() == nil)
}