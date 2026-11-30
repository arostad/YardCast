import Foundation

public enum TempestMessageType: String, Sendable, Equatable {
    case obsST = "obs_st"
    case rapidWind = "rapid_wind"
    case evtStrike = "evt_strike"
    case evtPrecip = "evt_precip"
    case hubStatus = "hub_status"
    case deviceStatus = "device_status"
}