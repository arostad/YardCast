import Foundation

public enum WebSocketTransportEvent: Sendable, Equatable {
    case connected
    case disconnected(Error?)
    case message(Data)
}

public protocol WebSocketTransporting: Sendable {
    func connect(url: URL) async throws
    func send(text: String) async throws
    func close() async
    func setEventHandler(_ handler: @escaping @Sendable (WebSocketTransportEvent) -> Void)
}

public enum WebSocketTransportError: Error, Sendable {
    case notConnected
    case encodingFailed
}