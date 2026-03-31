//
//  WeatherViewState.swift
//  FriendlyOctoMeme
//
//  Created by CT4TuEI3 on 31.03.2026.
//

import Foundation

enum WeatherViewState: Equatable {
    case loading
    case error(message: String)
    case content(viewModel: WeatherScreenViewModel)
}

struct WeatherScreenViewModel: Equatable {
    let title: String
    let current: WeatherCurrentViewModel
    let hourly: [WeatherHourlyItemViewModel]
    let daily: [WeatherDailyItemViewModel]
}

struct WeatherCurrentViewModel: Equatable {
    let locationTitle: String
    let temperatureText: String
    let feelsLikeText: String
    let conditionText: String
    let iconURLString: String?
}

struct WeatherHourlyItemViewModel: Equatable {
    let timeText: String
    let temperatureText: String
    let iconURLString: String?
}

struct WeatherDailyItemViewModel: Equatable {
    let dayTitle: String
    let conditionText: String
    let minMaxText: String
    let iconURLString: String?
}
