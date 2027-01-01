import Foundation

public enum MeteorologyHelpers: Sendable {
    /// Magnus formula dew point from °C and relative humidity (%).
    public static func dewPointCelsius(temperatureC: Double, relativeHumidityPercent: Double) -> Double {
        let a = 17.27
        let b = 237.7
        let rh = min(max(relativeHumidityPercent, 0.1), 100)
        let alpha = (a * temperatureC) / (b + temperatureC) + log(rh / 100)
        return (b * alpha) / (a - alpha)
    }

    /// Simple apparent temperature: heat index above ~26°C, wind chill below ~10°C, else air temp.
    public static func feelsLikeCelsius(temperatureC: Double, relativeHumidityPercent: Double, windAvgMPS: Double) -> Double {
        if temperatureC >= 26 {
            let tF = UnitConversions.celsiusToFahrenheit(temperatureC)
            let hi = heatIndexFahrenheit(tF: tF, rh: relativeHumidityPercent)
            return (hi - 32) * 5 / 9
        }
        if temperatureC <= 10 && windAvgMPS > 0.5 {
            let windKmh = UnitConversions.metersPerSecondToKilometersPerHour(windAvgMPS)
            let wc = 13.12 + 0.6215 * temperatureC - 11.37 * pow(windKmh, 0.16) + 0.3965 * temperatureC * pow(windKmh, 0.16)
            return wc
        }
        return temperatureC
    }

    private static func heatIndexFahrenheit(tF: Double, rh: Double) -> Double {
        let hi = -42.379 + 2.04901523 * tF + 10.14333127 * rh
            - 0.22475541 * tF * rh - 0.00683783 * tF * tF
            - 0.05481717 * rh * rh + 0.00122874 * tF * tF * rh
            + 0.00085282 * tF * rh * rh - 0.00000199 * tF * tF * rh * rh
        return hi
    }
}