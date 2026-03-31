//
//  WeatherPresenter.swift
//  FriendlyOctoMeme
//
//  Created by CT4TuEI3 on 31.03.2026.
//

import Foundation

protocol WeatherPresenterProtocol: AnyObject {
    func viewDidLoad()
    func didTapRetry()
}

final class WeatherPresenter: WeatherPresenterProtocol {
    
    weak var view: WeatherViewProtocol?
    
    private let weatherService: WeatherServiceProtocol
    private let coordinates: Coordinates
    
    private var isLoading = false
    
    init(weatherService: WeatherServiceProtocol,
         coordinates: Coordinates) {
        self.weatherService = weatherService
        self.coordinates = coordinates
    }
    
    func viewDidLoad() {
        load()
    }
    
    func didTapRetry() {
        load()
    }
    
    private func load() {
        guard !isLoading else { return }
        isLoading = true
        view?.render(state: .loading)
        
        let group = DispatchGroup()
        
        var currentResult: Result<WeatherCurrentResponseDTO, Error>?
        var forecastResult: Result<WeatherForecastResponseDTO, Error>?
        
        group.enter()
        weatherService.fetchCurrentWeather(coordinates: coordinates) { result in
            currentResult = result
            group.leave()
        }
        
        group.enter()
        weatherService.fetchForecast(coordinates: coordinates,
                                     days: WeatherAPIConfig.forecastDays) { result in
            forecastResult = result
            group.leave()
        }
        
        group.notify(queue: .main) { [weak self] in
            guard let self else { return }
            self.isLoading = false
            
            switch (currentResult, forecastResult) {
                case (.success(let current), .success(let forecast)):
                    let viewModel = self.makeViewModel(current: current, forecast: forecast)
                    self.view?.render(state: .content(viewModel: viewModel))
                case (.failure(let error), _):
                    self.view?.render(state: .error(message: error.localizedDescription))
                case (_, .failure(let error)):
                    self.view?.render(state: .error(message: error.localizedDescription))
                default:
                    self.view?.render(state: .error(message: "Unexpected error."))
            }
        }
    }
    
    private func makeViewModel(current: WeatherCurrentResponseDTO,
                               forecast: WeatherForecastResponseDTO) -> WeatherScreenViewModel {
        let locationTitle = current.location.name
        let currentVM = WeatherCurrentViewModel(
            locationTitle: locationTitle,
            temperatureText: TemperatureFormatting.celsiusText(current.current.tempC),
            feelsLikeText: "Feels like \(TemperatureFormatting.celsiusText(current.current.feelslikeC))",
            conditionText: current.current.condition.text,
            iconURLString: current.current.condition.icon
        )
        
        let hourlyItems = makeHourly(forecast: forecast, currentLocalTime: current.location.localtime)
        let dailyItems = makeDaily(forecast: forecast, currentLocalTime: current.location.localtime)
        
        return WeatherScreenViewModel(
            title: "Weather",
            current: currentVM,
            hourly: hourlyItems,
            daily: dailyItems
        )
    }
    
    private func makeHourly(forecast: WeatherForecastResponseDTO,
                            currentLocalTime: String) -> [WeatherHourlyItemViewModel] {
        guard let now = DateFormatters.apiLocalTime.date(from: currentLocalTime) else { return [] }
        let calendar = Calendar.current
        let nowHour = calendar.component(.hour, from: now)
        
        let todayHours = forecast.forecast.forecastday.first?.hour ?? []
        let remainingToday = todayHours.filter { hour in
            guard let date = DateFormatters.apiLocalTime.date(from: hour.time) else { return false }
            return calendar.component(.hour, from: date) >= nowHour
        }
        
        let nextDayHours = forecast.forecast.forecastday.dropFirst().first?.hour ?? []
        let combined = remainingToday + nextDayHours
        
        return combined.map { hour in
            let timeText: String
            if let date = DateFormatters.apiLocalTime.date(from: hour.time) {
                timeText = DateFormatters.hourOnly.string(from: date)
            } else {
                timeText = hour.time
            }
            
            return WeatherHourlyItemViewModel(
                timeText: timeText,
                temperatureText: TemperatureFormatting.celsiusText(hour.tempC),
                iconURLString: hour.condition.icon
            )
        }
    }
    
    private func makeDaily(forecast: WeatherForecastResponseDTO,
                           currentLocalTime: String) -> [WeatherDailyItemViewModel] {
        let calendar = Calendar.current
        let now = DateFormatters.apiLocalTime.date(from: currentLocalTime)
        
        return forecast.forecast.forecastday.prefix(3).map { day in
            let dayTitle: String
            if let date = DateFormatters.apiDayDate.date(from: day.date) {
                if let now = now, calendar.isDate(date, inSameDayAs: now) {
                    dayTitle = "Today"
                } else if let now = now, calendar.isDate(date,
                                                         inSameDayAs: calendar.date(byAdding: .day,
                                                                                    value: 1,
                                                                                    to: now) ?? now) {
                    dayTitle = "Tomorrow"
                } else {
                    dayTitle = DateFormatters.weekdayShort.string(from: date)
                }
            } else {
                dayTitle = day.date
            }
            
            let minText = TemperatureFormatting.celsiusText(day.day.minTempC)
            let maxText = TemperatureFormatting.celsiusText(day.day.maxTempC)
            
            return WeatherDailyItemViewModel(
                dayTitle: dayTitle,
                conditionText: day.day.condition.text,
                minMaxText: "\(minText) / \(maxText)",
                iconURLString: day.day.condition.icon
            )
        }
    }
}
