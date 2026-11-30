import Foundation
import Observation

@MainActor
@Observable
final class AppController {
    let model = AppModel()
    let coordinator: LiveDataCoordinator
    private var started = false

    init() {
        coordinator = LiveDataCoordinator(appModel: model)
    }

    func startIfNeeded(demoMode: Bool) {
        guard !started else { return }
        started = true
        coordinator.refreshTokenState()
        coordinator.start(demoMode: demoMode)
        coordinator.applySelection()
        if demoMode {
            model.isDemoMode = true
            model.locations = DemoLiveDataSource.sampleLocations
            model.selectedLocationID = model.locations.first?.id
            model.liveConditions = DemoLiveDataSource.conditions()
            model.discoveredHubs = DemoLiveDataSource.sampleHubs
            model.cloudStations = DemoLiveDataSource.sampleStations
            model.tokenConfigured = true
            model.applyUnitSystem(.imperial)
        }
    }
}