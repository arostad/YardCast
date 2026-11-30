import Foundation
import Observation
import YardCastCore

@MainActor
@Observable
final class AppModel {
    var connectionMode: ConnectionMode = .automatic
    var unitSystem: UnitSystem = .imperial
    var unitPreferences: UnitPreferences = .imperialDefaults
    var locations: [YardLocation] = []
    var selectedLocationID: UUID?
    var discoveredHubs: [DiscoveredLANHub] = []
    var cloudStations: [TempestStation] = []
    var liveConditions: LiveConditions?
    var tokenConfigured: Bool = false
    var isDemoMode: Bool = false

    var selectedLocation: YardLocation? {
        guard let id = selectedLocationID ?? locations.first?.id else { return locations.first }
        return locations.first { $0.id == id }
    }

    init() {
        selectedLocationID = locations.first?.id
    }

    func applyUnitSystem(_ system: UnitSystem) {
        unitSystem = system
        switch system {
        case .imperial:
            unitPreferences = .imperialDefaults
        case .metric:
            unitPreferences = .metricDefaults
        case .custom:
            break
        }
    }

    func formattedLive(now: Date = Date()) -> FormattedLiveConditions? {
        guard let liveConditions else { return nil }
        return LiveConditionsFormatting.format(liveConditions, units: unitPreferences, now: now)
    }
}