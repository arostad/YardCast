import Foundation

public struct TempestStationsResponse: Sendable, Equatable {
    public let stations: [TempestStation]

    public init(stations: [TempestStation]) {
        self.stations = stations
    }
}

public struct TempestStation: Sendable, Equatable, Identifiable {
    public var id: Int { stationID }
    public let stationID: Int
    public let name: String
    public let latitude: Double?
    public let longitude: Double?
    public let devices: [TempestDevice]

    public init(stationID: Int, name: String, latitude: Double?, longitude: Double?, devices: [TempestDevice]) {
        self.stationID = stationID
        self.name = name
        self.latitude = latitude
        self.longitude = longitude
        self.devices = devices
    }
}

public struct TempestDevice: Sendable, Equatable, Identifiable {
    public var id: Int { deviceID }
    public let deviceID: Int
    public let deviceType: String
    public let serialNumber: String
    public let firmwareRevision: String?

    public init(deviceID: Int, deviceType: String, serialNumber: String, firmwareRevision: String?) {
        self.deviceID = deviceID
        self.deviceType = deviceType
        self.serialNumber = serialNumber
        self.firmwareRevision = firmwareRevision
    }
}

public struct DiscoveredLANHub: Sendable, Equatable, Identifiable {
    public var id: String { hubSerial }
    public let hubSerial: String
    public var lastSeenAt: Date
    public var deviceSerials: Set<String>

    public init(hubSerial: String, lastSeenAt: Date, deviceSerials: Set<String> = []) {
        self.hubSerial = hubSerial
        self.lastSeenAt = lastSeenAt
        self.deviceSerials = deviceSerials
    }
}