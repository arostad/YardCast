import Foundation
import YardCastCore

enum DemoLiveDataSource {
    static func conditions(now: Date = Date()) -> LiveConditions {
        let conditions = LiveConditions(
            source: .demo,
            updatedAt: now.addingTimeInterval(-12),
            airTemperatureC: 22.37,
            feelsLikeC: 23.1,
            relativeHumidityPercent: 50.26,
            dewPointC: 11.4,
            windAvgMPS: 0.22,
            windGustMPS: 0.27,
            windDirectionDegrees: 144,
            rapidWindMPS: 0.18,
            rapidWindDirectionDegrees: 150,
            rapidWindUpdatedAt: now.addingTimeInterval(-3),
            stationPressureMB: 1017.57,
            pressureTrend: .steady,
            rainTodayMM: 0,
            uvIndex: 0.03,
            solarRadiation: 328,
            lastLightningStrikeAt: nil,
            lastLightningDistanceKM: nil,
            batteryVolts: 2.41
        )
        return conditions
    }

    static let sampleLocations: [YardLocation] = [
        YardLocation(displayName: "Demo station", tempestStationIDs: [12345], tempestDeviceIDs: [222], udpDeviceSerials: ["ST-DOCEXAMPLE"], udpHubSerials: ["HB-DOCEXAMPLE"]),
    ]

    static let sampleHubs: [DiscoveredLANHub] = [
        DiscoveredLANHub(hubSerial: "HB-DOCEXAMPLE", lastSeenAt: Date(), deviceSerials: ["ST-DOCEXAMPLE"]),
    ]

    static let sampleStations: [TempestStation] = [
        TempestStation(
            stationID: 12345,
            name: "Demo station",
            latitude: 27.84,
            longitude: -82.75,
            devices: [
                TempestDevice(deviceID: 111, deviceType: "HB", serialNumber: "HB-DOCEXAMPLE", firmwareRevision: "35"),
                TempestDevice(deviceID: 222, deviceType: "ST", serialNumber: "ST-DOCEXAMPLE", firmwareRevision: "129"),
            ]
        ),
    ]
}