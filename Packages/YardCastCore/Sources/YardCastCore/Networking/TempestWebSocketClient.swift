import Foundation

public struct TempestListenRequest: Sendable, Equatable {
    public let type: String
    public let deviceID: Int
    public let messageID: String

    public init(kind: ListenKind, deviceID: Int, messageID: String) {
        self.type = kind.rawValue
        self.deviceID = deviceID
        self.messageID = messageID
    }

    public enum ListenKind: String, Sendable {
        case obs = "listen_start"
        case rapidWind = "listen_rapid_start"
    }

    public var jsonObject: [String: Any] {
        ["type": type, "device_id": deviceID, "id": messageID]
    }
}

/// One shared WeatherFlow WebSocket with listen subscriptions and exponential reconnect.
public actor TempestWebSocketClient {
    public enum State: Sendable, Equatable {
        case idle
        case connecting
        case connected
        case backingOff(until: Date)
    }

    private let transport: any WebSocketTransporting
    private var token: String?
    private var deviceIDs: Set<Int> = []
    private var state: State = .idle
    private var backoffSeconds: Double = 1
    private let maxBackoffSeconds: Double = 120
    private let idleDisconnectGrace: TimeInterval = 30
    private var lastInboundAt: Date?
    private var reconnectTask: Task<Void, Never>?
    private var messageHandler: (@Sendable (Data) -> Void)?

    public init(transport: any WebSocketTransporting) {
        self.transport = transport
        transport.setEventHandler { [weak self] event in
            guard let self else { return }
            Task { await self.handleTransportEvent(event) }
        }
    }

    public func setMessageHandler(_ handler: @escaping @Sendable (Data) -> Void) {
        messageHandler = handler
    }

    public func updateCredentials(token: String?, deviceIDs: Set<Int>) async {
        self.token = token
        self.deviceIDs = deviceIDs
        reconnectTask?.cancel()
        await transport.close()
        state = .idle
        backoffSeconds = 1
        if token != nil, !deviceIDs.isEmpty {
            await connectIfNeeded(force: true)
        }
    }

    public func currentState() -> State { state }

    private func connectIfNeeded(force: Bool = false) async {
        guard let token, !deviceIDs.isEmpty else { return }
        if case .connected = state, !force { return }
        if case .connecting = state { return }
        state = .connecting
        let url = URL(string: "wss://ws.weatherflow.com/swd/data?token=\(token)")!
        do {
            try await transport.connect(url: url)
        } catch {
            scheduleReconnect()
        }
    }

    private func handleTransportEvent(_ event: WebSocketTransportEvent) async {
        switch event {
        case .connected:
            state = .connected
            backoffSeconds = 1
            lastInboundAt = Date()
            await sendListenStarts()
        case .disconnected:
            state = .idle
            scheduleReconnect()
        case .message(let data):
            lastInboundAt = Date()
            messageHandler?(data)
            await maybeHandleIdleDisconnect()
        }
    }

    private func maybeHandleIdleDisconnect() async {
        guard let lastInboundAt else { return }
        let idle = Date().timeIntervalSince(lastInboundAt)
        // WeatherFlow closes idle sockets after ~10 minutes; reconnect proactively after long silence.
        if idle > 9 * 60 {
            await transport.close()
            scheduleReconnect()
        }
    }

    private func sendListenStarts() async {
        for deviceID in deviceIDs.sorted() {
            for kind in [TempestListenRequest.ListenKind.obs, .rapidWind] {
                let request = TempestListenRequest(kind: kind, deviceID: deviceID, messageID: UUID().uuidString)
                guard let json = try? JSONSerialization.data(withJSONObject: request.jsonObject),
                      let text = String(data: json, encoding: .utf8) else {
                    continue
                }
                try? await transport.send(text: text)
            }
        }
    }

    private func scheduleReconnect() {
        reconnectTask?.cancel()
        let delay = backoffSeconds
        backoffSeconds = min(backoffSeconds * 2, maxBackoffSeconds)
        let resumeAt = Date().addingTimeInterval(delay)
        state = .backingOff(until: resumeAt)
        reconnectTask = Task {
            try? await Task.sleep(nanoseconds: UInt64(delay * 1_000_000_000))
            guard !Task.isCancelled else { return }
            await connectIfNeeded(force: true)
        }
    }
}