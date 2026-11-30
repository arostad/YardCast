import Foundation
import os

public final class MockWebSocketTransport: @unchecked Sendable, WebSocketTransporting {
    private let lock = OSAllocatedUnfairLock()
    private var handler: (@Sendable (WebSocketTransportEvent) -> Void)?
    public private(set) var sentTexts: [String] = []
    public private(set) var connectCount = 0
    public private(set) var lastURL: URL?

    public init() {}

    public func connect(url: URL) async throws {
        lock.withLock {
            connectCount += 1
            lastURL = url
        }
        dispatch(.connected)
    }

    public func send(text: String) async throws {
        lock.withLock {
            sentTexts.append(text)
        }
    }

    public func close() async {
        dispatch(.disconnected)
    }

    public func setEventHandler(_ handler: @escaping @Sendable (WebSocketTransportEvent) -> Void) {
        lock.withLock {
            self.handler = handler
        }
    }

    public func simulateMessage(_ data: Data) {
        dispatch(.message(data))
    }

    public func simulateDisconnect() {
        dispatch(.disconnected)
    }

    private func dispatch(_ event: WebSocketTransportEvent) {
        let handler = lock.withLock { self.handler }
        handler?(event)
    }
}