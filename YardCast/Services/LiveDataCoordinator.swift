import Foundation
import YardCastCore

@MainActor
final class LiveDataCoordinator {
    private let appModel: AppModel
    private let tokenStore: any SecureTokenStoring
    private let httpClient: any HTTPClienting
    private let udpListener: UDPListenerService
    private let webSocketTransport: URLSessionWebSocketTransport

    private var discovery = UDPDiscoveryStateMachine()
    private var failover = SourceFailoverPolicy()
    private var pressureTrend = PressureTrendTracker()
    private var serialIndex: [String: SerialDeviceMapper.Mapping] = [:]
    private var webSocketClient: TempestWebSocketClient
    private var udpTask: Task<Void, Never>?
    private var refreshTask: Task<Void, Never>?
    private var lastUDPPacketAt: Date?
    private var lastCloudAt: Date?
    private var selectedDeviceSerial: String?
    private var selectedDeviceID: Int?
    private var selectedStationID: Int?

    init(
        appModel: AppModel,
        tokenStore: any SecureTokenStoring = MacKeychainTokenStore(),
        httpClient: any HTTPClienting = URLSessionHTTPClient()
    ) {
        self.appModel = appModel
        self.tokenStore = tokenStore
        self.httpClient = httpClient
        self.udpListener = UDPListenerService()
        self.webSocketTransport = URLSessionWebSocketTransport()
        self.webSocketClient = TempestWebSocketClient(transport: webSocketTransport)
    }

    func start(demoMode: Bool) {
        if demoMode {
            appModel.isDemoMode = true
            appModel.liveConditions = DemoLiveDataSource.conditions()
            appModel.discoveredHubs = DemoLiveDataSource.sampleHubs
            appModel.cloudStations = DemoLiveDataSource.sampleStations
            return
        }
        appModel.isDemoMode = false
        udpTask = Task { await runUDP() }
        refreshTask = Task { await runCloudRefreshLoop() }
        Task {
            await webSocketClient.setMessageHandler { [weak self] data in
                Task { @MainActor in self?.handleWebSocketMessage(data) }
            }
        }
        Task { await refreshCloudCatalog() }
    }

    func stop() {
        udpTask?.cancel()
        refreshTask?.cancel()
        Task { await udpListener.stop() }
        Task { await webSocketClient.updateCredentials(token: nil, deviceIDs: []) }
    }

    func refreshTokenState() {
        appModel.tokenConfigured = (try? tokenStore.loadToken()) != nil
    }

    func saveToken(_ token: String?) throws {
        try tokenStore.saveToken(token)
        appModel.tokenConfigured = token != nil
        Task { await refreshCloudCatalog() }
    }

    func applySelection() {
        guard let location = appModel.selectedLocation else { return }
        selectedDeviceSerial = location.udpDeviceSerials.first
        selectedDeviceID = location.tempestDeviceIDs.first
        selectedStationID = location.tempestStationIDs.first
        if let serial = selectedDeviceSerial, let mapped = serialIndex[serial] {
            selectedDeviceID = mapped.deviceID
            selectedStationID = mapped.stationID
        }
        Task {
            let token = try? tokenStore.loadToken()
            if let token, let deviceID = selectedDeviceID {
                await webSocketClient.updateCredentials(token: token, deviceIDs: [deviceID])
            }
        }
    }

    private func runUDP() async {
        await udpListener.setHandler { [weak self] data, date in
            Task { @MainActor in self?.ingestUDP(data: data, receivedAt: date) }
        }
        do {
            try await udpListener.start()
        } catch {
            NSLog("YardCast UDP start error: \(error)")
        }
    }

    private func ingestUDP(data: Data, receivedAt: Date) {
        guard appModel.connectionMode != .cloudOnly else { return }
        guard let envelope = discovery.ingest(data: data, receivedAt: receivedAt) else { return }
        appModel.discoveredHubs = discovery.discoveredHubs
        guard let serial = envelope.deviceSerial, serial == selectedDeviceSerial else { return }
        lastUDPPacketAt = receivedAt
        guard case .local = resolvedSource(now: receivedAt) else { return }

        if let message = try? TempestUDPParser.parse(data: data) {
            switch message {
            case .obsST(let obs):
                let trend = pressureTrend.record(millibars: obs.stationPressureMB, at: receivedAt)
                var built = LiveConditionsBuilder.fromUDP(obs: obs, source: .local, pressureTrend: trend)
                appModel.liveConditions = built
            case .rapidWind(let wind):
                guard var conditions = appModel.liveConditions else { return }
                LiveConditionsBuilder.applyRapidWind(wind, to: &conditions)
                conditions.source = .local
                appModel.liveConditions = conditions
            case .evtStrike(let strike):
                guard var conditions = appModel.liveConditions else { return }
                LiveConditionsBuilder.applyStrike(strike, to: &conditions)
                conditions.source = .local
                appModel.liveConditions = conditions
            default:
                break
            }
        }
    }

    private func handleWebSocketMessage(_ data: Data) {
        guard appModel.connectionMode != .localOnly else { return }
        guard let serial = selectedDeviceSerial else { return }
        guard case .cloud = resolvedSource(now: Date()) else { return }
        guard let routed = try? TempestWebSocketMessageRouter.route(data: data) else { return }
        lastCloudAt = Date()
        switch routed {
        case .obsST(let obs):
            let trend = pressureTrend.record(millibars: obs.stationPressureMB, at: Date())
            appModel.liveConditions = LiveConditionsBuilder.fromAPI(obs: obs, source: .cloud, pressureTrend: trend)
        case .rapidWind(let wind):
            guard var conditions = appModel.liveConditions else { return }
            LiveConditionsBuilder.applyRapidWind(wind, to: &conditions)
            conditions.source = .cloud
            appModel.liveConditions = conditions
        case .strike(let strike):
            guard var conditions = appModel.liveConditions else { return }
            LiveConditionsBuilder.applyStrike(strike, to: &conditions)
            conditions.source = .cloud
            appModel.liveConditions = conditions
        default:
            break
        }
    }

    private func resolvedSource(now: Date) -> DataSource? {
        failover.activeSource(
            mode: appModel.connectionMode,
            now: now,
            lastUDPPacketAt: lastUDPPacketAt,
            cloudAvailable: appModel.tokenConfigured
        )
    }

    private func refreshCloudCatalog() async {
        guard let token = try? tokenStore.loadToken() else {
            appModel.cloudStations = []
            serialIndex = [:]
            return
        }
        do {
            let response = try await TempestRESTClient.fetchStations(token: token, client: httpClient)
            appModel.cloudStations = response.stations
            serialIndex = SerialDeviceMapper.buildIndex(from: response)
            mergeCloudStationsIntoLocations(response)
            applySelection()
        } catch {
            NSLog("YardCast stations fetch failed")
        }
    }

    private func mergeCloudStationsIntoLocations(_ response: TempestStationsResponse) {
        for station in response.stations {
            var existingIndex = appModel.locations.firstIndex { location in
                location.tempestStationIDs.contains(station.stationID)
                    || station.devices.contains { device in
                        location.udpDeviceSerials.contains(device.serialNumber)
                    }
            }
            var location: YardLocation
            if let existingIndex {
                location = appModel.locations[existingIndex]
            } else {
                location = YardLocation(displayName: station.name)
                appModel.locations.append(location)
                existingIndex = appModel.locations.count - 1
            }
            location.registerTempestStation(station.stationID)
            for device in station.devices {
                location.registerTempestDevice(device.deviceID)
                if device.deviceType.lowercased().contains("hb") || device.deviceType.lowercased().contains("hub") {
                    location.registerUDPHubSerial(device.serialNumber)
                } else {
                    location.registerUDPDeviceSerial(device.serialNumber)
                }
            }
            if let idx = existingIndex {
                appModel.locations[idx] = location
            }
            if appModel.selectedLocationID == nil {
                appModel.selectedLocationID = location.id
            }
        }
    }

    private func runCloudRefreshLoop() async {
        while !Task.isCancelled {
            try? await Task.sleep(nanoseconds: 60 * 1_000_000_000)
            guard appModel.connectionMode != .localOnly else { continue }
            guard let token = try? tokenStore.loadToken(), let stationID = selectedStationID else { continue }
            guard case .cloud = resolvedSource(now: Date()) else { continue }
            do {
                let obs = try await TempestRESTClient.fetchLatestObservation(stationID: stationID, token: token, client: httpClient)
                let trend = pressureTrend.record(millibars: obs.stationPressureMB, at: Date())
                appModel.liveConditions = LiveConditionsBuilder.fromAPI(obs: obs, source: .cloud, pressureTrend: trend)
                lastCloudAt = Date()
            } catch {
                continue
            }
        }
    }
}