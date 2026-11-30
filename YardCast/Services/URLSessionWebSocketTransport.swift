import Foundation
import os
import YardCastCore

final class URLSessionWebSocketTransport: @unchecked Sendable, WebSocketTransporting {
    private let lock = OSAllocatedUnfairLock()
    private var handler: (@Sendable (WebSocketTransportEvent) -> Void)?
    private var task: URLSessionWebSocketTask?
    private let session: URLSession
    private var receiveLoopRunning = false

    init(session: URLSession = .shared) {
        self.session = session
    }

    func connect(url: URL) async throws {
        await close()
        let task = session.webSocketTask(with: url)
        lock.withLock {
            self.task = task
            receiveLoopRunning = true
        }
        task.resume()
        dispatch(.connected)
        Task { await receiveLoop() }
    }

    func send(text: String) async throws {
        let task = lock.withLock { self.task }
        guard let task else { throw WebSocketTransportError.notConnected }
        try await task.send(.string(text))
    }

    func close() async {
        lock.withLock {
            receiveLoopRunning = false
            task?.cancel(with: .goingAway, reason: nil)
            task = nil
        }
    }

    func setEventHandler(_ handler: @escaping @Sendable (WebSocketTransportEvent) -> Void) {
        lock.withLock {
            self.handler = handler
        }
    }

    private func receiveLoop() async {
        while true {
            let active = lock.withLock { (receiveLoopRunning, task) }
            guard active.0, let task = active.1 else { return }
            do {
                let message = try await task.receive()
                switch message {
                case .data(let data):
                    dispatch(.message(data))
                case .string(let text):
                    if let data = text.data(using: .utf8) {
                        dispatch(.message(data))
                    }
                @unknown default:
                    break
                }
            } catch {
                lock.withLock { receiveLoopRunning = false }
                dispatch(.disconnected)
                return
            }
        }
    }

    private func dispatch(_ event: WebSocketTransportEvent) {
        let handler = lock.withLock { self.handler }
        handler?(event)
    }
}