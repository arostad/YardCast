import Foundation

public final class MockWebSocketTransport: @unchecked Sendable, WebSocketTransporting {
    private let lock = NSLock()
    private nonisolated(unsafe) var handler: (@Sendable (WebSocketTransportEvent) -> Void)?
    public private(set) var sentTexts: [String] = []
    public private(set) var connectCount = 0
    public private(set) var lastURL: URL?

    public init() {}

    public func connect(url: URL) async throws {
        lock.lock()
        connectCount += 1
        lastURL = url
        lock.unlock()
        dispatch(.connected)
    }

    public func send(text: String) async throws {
        lock.lock()
        sentTexts.append(text)
        lock.unlock()
    }

    public func close() async {
        dispatch(.disconnected(nil))
    }

    public func setEventHandler(_ handler: @escaping @Sendable (WebSocketTransportEvent) -> Void) {
        lock.lock()
        self.handler = handler
        lock.unlock()
    }

    public func simulateMessage(_ data: Data) {
        dispatch(.message(data))
    }

    public func simulateDisconnect() {
        dispatch(.disconnected(nil))
    }

    private func dispatch(_ event: WebSocketTransportEvent) {
        lock.lock()
        let handler = self.handler
        lock.unlock()
        handler?(event)
    }
}