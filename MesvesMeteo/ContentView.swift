import SwiftUI

struct ContentView: View {
    @State private var viewModel = WeatherViewModel()

    private let timeFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "HH:mm"
        f.timeZone = TimeZone(identifier: "Europe/Paris")
        return f
    }()

    private let dayFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "EEEE d MMMM"
        f.timeZone = TimeZone(identifier: "Europe/Paris")
        f.locale = Locale(identifier: "fr_FR")
        return f
    }()

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isLoading && viewModel.hourlyWeather.isEmpty {
                    ProgressView("Loading weather...")
                } else if let error = viewModel.errorMessage, viewModel.hourlyWeather.isEmpty {
                    ContentUnavailableView("Error", systemImage: "exclamationmark.triangle", description: Text(error))
                } else {
                    weatherList
                }
            }
            .navigationTitle("Mesves-sur-Loire")
            .navigationBarTitleDisplayMode(.large)
        }
        .task {
            await viewModel.fetch()
        }
    }

    private var weatherList: some View {
        List {
            if let temp = viewModel.currentTemperature {
                Section {
                    HStack {
                        Text(String(format: "%.0f°C", temp))
                            .font(.system(size: 48, weight: .thin))
                        Spacer()
                        Text("Now")
                            .foregroundStyle(.secondary)
                    }
                }
            }
            ForEach(groupedByDay, id: \.0) { day, hours in
                Section(dayFormatter.string(from: day)) {
                    ForEach(hours) { hour in
                        hourRow(hour)
                    }
                }
            }
        }
        .refreshable {
            await viewModel.fetch()
        }
    }

    private var groupedByDay: [(Date, [HourlyWeather])] {
        let calendar = Calendar.current
        let grouped = Dictionary(grouping: viewModel.hourlyWeather) { entry in
            calendar.startOfDay(for: entry.time)
        }
        return grouped.sorted { $0.key < $1.key }
    }

    private func hourRow(_ hour: HourlyWeather) -> some View {
        HStack(spacing: 8) {
            Text(timeFormatter.string(from: hour.time))
                .font(.system(.subheadline, design: .monospaced))
                .lineLimit(1)
                .fixedSize()
                .frame(width: 48, alignment: .leading)

            Image(systemName: WeatherIcons.symbolName(for: hour.weatherCode))
                .symbolRenderingMode(.multicolor)
                .font(.body)
                .frame(width: 24)

            Text(String(format: "%.0f°", hour.temperature))
                .font(.headline)
                .frame(width: 36, alignment: .trailing)

            Spacer()

            HStack(spacing: 2) {
                Image(systemName: "wind")
                Text(String(format: "%.0f %@", hour.windSpeed, hour.windDirectionLabel))
            }
            .font(.caption)
            .foregroundStyle(.secondary)
            .lineLimit(1)

            if hour.precipitationProbability > 0 {
                HStack(spacing: 2) {
                    Image(systemName: "drop.fill")
                    Text("\(hour.precipitationProbability)%")
                }
                .font(.caption)
                .foregroundStyle(.blue)
                .frame(width: 48, alignment: .trailing)
            } else {
                Color.clear.frame(width: 48)
            }
        }
        .accessibilityLabel("\(timeFormatter.string(from: hour.time)), \(WeatherIcons.description(for: hour.weatherCode)), \(String(format: "%.0f", hour.temperature)) degrees")
    }
}

#Preview {
    ContentView()
}
