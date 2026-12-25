import UIKit

struct Place: Decodable, Sendable {
    let name: String
    let country: String?
    let latitude: Double
    let longitude: Double
}

struct DailyForecast: Sendable {
    /// Midnight at the start of the day, in the time zone of the place.
    let date: Date
    let condition: Condition
    let mean: Double
    let min: Double
    let max: Double
}

struct Forecast: Sendable {
    let place: Place
    let timeZone: TimeZone
    /// Today and tomorrow.
    let days: [DailyForecast]
}

/// Weather from a WMO weather code, https://open-meteo.com/en/docs
struct Condition: Sendable {
    let text: String
    let symbol: String

    init(code: Int) {
        (text, symbol) = switch code {
        case 0: ("Clear sky", "sun.max.fill")
        case 1, 2: ("Partly cloudy", "cloud.sun.fill")
        case 3: ("Cloudy", "cloud.fill")
        case 45, 48: ("Fog", "cloud.fog.fill")
        case 51...57: ("Drizzle", "cloud.drizzle.fill")
        case 61...67, 80...82: ("Rain", "cloud.rain.fill")
        case 71...77, 85, 86: ("Snow", "cloud.snow.fill")
        case 95...99: ("Thunderstorm", "cloud.bolt.rain.fill")
        default: ("Unknown", "questionmark.circle")
        }
    }

    /// The colors of the symbol's layers. The multicolor symbols have white clouds, which disappear on a white background.
    var colors: [UIColor] {
        switch symbol {
        case "sun.max.fill": [.systemYellow, .systemYellow]
        case "cloud.sun.fill": [.systemGray, .systemYellow]
        case "cloud.fog.fill": [.systemGray, .systemGray]
        case "cloud.bolt.rain.fill": [.systemGray, .systemYellow, .systemCyan]
        default: [.systemGray, .systemCyan]
        }
    }
}
