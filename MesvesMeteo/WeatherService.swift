import Foundation

struct ForecastResponse: Codable {
    let hourly: HourlyData

    struct HourlyData: Codable {
        let time: [String]
        let temperature_2m: [Double]
        let apparent_temperature: [Double]
        let relative_humidity_2m: [Int]
        let precipitation_probability: [Int]
        let precipitation: [Double]
        let weather_code: [Int]
        let wind_speed_10m: [Double]
        let wind_direction_10m: [Double]
        let uv_index: [Double]
    }
}

struct HourlyWeather: Identifiable {
    let id = UUID()
    let time: Date
    let temperature: Double
    let apparentTemperature: Double
    let humidity: Int
    let precipitationProbability: Int
    let precipitation: Double
    let weatherCode: Int
    let windSpeed: Double
    let windDirection: Double
    let uvIndex: Double

    var windDirectionLabel: String {
        let dirs = ["N", "NE", "E", "SE", "S", "SW", "W", "NW"]
        let index = Int((windDirection + 22.5).truncatingRemainder(dividingBy: 360) / 45)
        return dirs[index]
    }
}

enum WeatherError: Error, LocalizedError {
    case invalidURL
    case decodingFailed

    var errorDescription: String? {
        switch self {
        case .invalidURL: return "Invalid API URL"
        case .decodingFailed: return "Failed to decode weather data"
        }
    }
}

struct WeatherService {
    private static let apiURL = "https://api.open-meteo.com/v1/forecast?latitude=47.12&longitude=3.03&hourly=temperature_2m,relative_humidity_2m,precipitation_probability,precipitation,weather_code,wind_speed_10m,wind_direction_10m,apparent_temperature,uv_index&timezone=Europe/Paris&forecast_days=2"

    private static let iso8601Formatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd'T'HH:mm"
        f.timeZone = TimeZone(identifier: "Europe/Paris")
        return f
    }()

    func fetchForecast() async throws -> [HourlyWeather] {
        guard let url = URL(string: Self.apiURL) else {
            throw WeatherError.invalidURL
        }

        let (data, _) = try await URLSession.shared.data(from: url)
        let response = try JSONDecoder().decode(ForecastResponse.self, from: data)
        let h = response.hourly

        return h.time.indices.compactMap { i in
            guard let date = Self.iso8601Formatter.date(from: h.time[i]) else { return nil }
            return HourlyWeather(
                time: date,
                temperature: h.temperature_2m[i],
                apparentTemperature: h.apparent_temperature[i],
                humidity: h.relative_humidity_2m[i],
                precipitationProbability: h.precipitation_probability[i],
                precipitation: h.precipitation[i],
                weatherCode: h.weather_code[i],
                windSpeed: h.wind_speed_10m[i],
                windDirection: h.wind_direction_10m[i],
                uvIndex: h.uv_index[i]
            )
        }
    }
}
