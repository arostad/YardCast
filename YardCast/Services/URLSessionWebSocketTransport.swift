import Foundation
import YardCastCore

final class URLSessionWebSocketTransport: @unchecked Sendable, WebSocketTransporting {
    private let lock = NSLock()
    private nonisolated(unsafe) var handler: (@Sendable (WebSocketTransportEvent) -> Void)?
    private var task: URLSessionWebSocketTask?
    private let session: URLSession
    private var receiveLoopRunning = false

    init(session: URLSession = .shared) {
        self.session = session
    }

    func connect(url: URL) async throws {
        await close()
        let task = session.webSocketTask(with: url)
        self.task = task
        task.resume()
        receiveLoopRunning = true
        dispatch(.connected)
        Task { await receiveLoop() }
    }

    func send(text: String) async throws {
        guard let task else { throw WebSocketTransportError.notConnected }
        try await task.send(.string(text))
    }

    func close() async {
        receiveLoopRunning = false
        task?.cancel(with: .goingAway, reason: nil)
        task = nil
    }

    func setEventHandler(_ handler: @escaping @Sendable (WebSocketTransportEvent) -> Void) {
        lock.lock()
        self.handler = handler
        lock.unlock()
    }

    private func receiveLoop() async {
        while receiveLoopRunning, let task {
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
                receiveLoopRunning = false
                dispatch(.disconnected(error))
                break
            }
        }
    }

    private func dispatch(_ event: WebSocketTransportEvent) {
        lock.lock()
        let handler = self.handler
        lock.unlock()
        handler?(event)
    }
}