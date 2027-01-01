import Foundation
import Network
import YardCastCore

actor UDPListenerService {
    private var listener: NWListener?
    private var onPacket: (@Sendable (Data, Date) -> Void)?

    func setHandler(_ handler: @escaping @Sendable (Data, Date) -> Void) {
        onPacket = handler
    }

    func start() throws {
        guard listener == nil else { return }
        let params = NWParameters.udp
        params.allowLocalEndpointReuse = true
        guard let port = NWEndpoint.Port(rawValue: UDPDiscoveryStateMachine.tempestUDPPort) else {
            throw UDPListenerError.invalidPort
        }
        let listener = try NWListener(using: params, on: port)
        self.listener = listener
        listener.newConnectionHandler = { [weak self] connection in
            connection.start(queue: .global(qos: .utility))
            Task { await self?.receive(on: connection) }
        }
        listener.stateUpdateHandler = { state in
            if case .failed(let error) = state {
                NSLog("YardCast UDP listener failed: \(error)")
            }
        }
        listener.start(queue: .global(qos: .utility))
    }

    func stop() {
        listener?.cancel()
        listener = nil
    }

    private func receive(on connection: NWConnection) async {
        connection.receiveMessage { [weak self] data, _, _, _ in
            guard let self, let data else { return }
            let receivedAt = Date()
            Task { await self.deliver(data: data, receivedAt: receivedAt) }
            Task { await self.receive(on: connection) }
        }
    }

    private func deliver(data: Data, receivedAt: Date) async {
        onPacket?(data, receivedAt)
    }
}

enum UDPListenerError: Error {
    case invalidPort
}