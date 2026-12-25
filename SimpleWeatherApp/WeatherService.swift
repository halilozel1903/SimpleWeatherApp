import Foundation

enum WeatherError: LocalizedError {
    case cityNotFound(String)
    case badResponse

    var errorDescription: String? {
        switch self {
        case .cityNotFound(let city): "No place is called \"\(city)\"."
        case .badResponse: "The weather service did not answer as expected."
        }
    }
}

/// Reads forecasts from Open-Meteo, which needs no API key.
struct WeatherService: Sendable {
    func forecast(for city: String) async throws -> Forecast {
        let place = try await findPlace(city)
        let response: ForecastResponse = try await get("https://api.open-meteo.com/v1/forecast", [
            URLQueryItem(name: "latitude", value: "\(place.latitude)"),
            URLQueryItem(name: "longitude", value: "\(place.longitude)"),
            URLQueryItem(
                name: "daily",
                value: "weather_code,temperature_2m_mean,temperature_2m_min,temperature_2m_max"
            ),
            URLQueryItem(name: "timezone", value: "auto"),
            URLQueryItem(name: "timeformat", value: "unixtime"),
            URLQueryItem(name: "forecast_days", value: "2"),
        ])
        return try response.forecast(for: place)
    }

    private func findPlace(_ city: String) async throws -> Place {
        let response: GeocodingResponse = try await get("https://geocoding-api.open-meteo.com/v1/search", [
            URLQueryItem(name: "name", value: city),
            URLQueryItem(name: "count", value: "1"),
            URLQueryItem(name: "language", value: "en"),
        ])
        guard let place = response.results?.first else { throw WeatherError.cityNotFound(city) }
        return place
    }

    private func get<Response: Decodable>(_ address: String, _ query: [URLQueryItem]) async throws -> Response {
        guard var components = URLComponents(string: address) else { throw WeatherError.badResponse }
        components.queryItems = query
        guard let url = components.url else { throw WeatherError.badResponse }
        let (data, response) = try await URLSession.shared.data(from: url)
        guard (response as? HTTPURLResponse)?.statusCode == 200 else { throw WeatherError.badResponse }
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        return try decoder.decode(Response.self, from: data)
    }
}

private struct GeocodingResponse: Decodable {
    let results: [Place]?
}

private struct ForecastResponse: Decodable {
    struct Daily: Decodable {
        let time: [TimeInterval]
        let weatherCode: [Int]
        let mean: [Double]
        let min: [Double]
        let max: [Double]

        private enum CodingKeys: String, CodingKey {
            case time
            case weatherCode
            case mean = "temperature2mMean"
            case min = "temperature2mMin"
            case max = "temperature2mMax"
        }
    }

    let timezone: String
    let daily: Daily

    func forecast(for place: Place) throws -> Forecast {
        let count = daily.time.count
        let columns = [daily.weatherCode.count, daily.mean.count, daily.min.count, daily.max.count]
        guard count == 2, columns.allSatisfy({ $0 == count }) else { throw WeatherError.badResponse }
        let days = daily.time.indices.map { index in
            DailyForecast(
                date: Date(timeIntervalSince1970: daily.time[index]),
                condition: Condition(code: daily.weatherCode[index]),
                mean: daily.mean[index],
                min: daily.min[index],
                max: daily.max[index]
            )
        }
        return Forecast(place: place, timeZone: TimeZone(identifier: timezone) ?? .gmt, days: days)
    }
}
