import Foundation

@Observable
class WeatherViewModel {
    var hourlyWeather: [HourlyWeather] = []
    var isLoading = false
    var errorMessage: String?

    private let service = WeatherService()

    var currentTemperature: Double? {
        let now = Date()
        return hourlyWeather.min(by: {
            abs($0.time.timeIntervalSince(now)) < abs($1.time.timeIntervalSince(now))
        })?.temperature
    }

    func fetch() async {
        isLoading = true
        errorMessage = nil
        do {
            hourlyWeather = try await service.fetchForecast()
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }
}
