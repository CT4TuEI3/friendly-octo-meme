//
//  WeatherAPIConfig.swift
//  FriendlyOctoMeme
//
//  Created by CT4TuEI3 on 31.03.2026.
//

import Foundation

enum WeatherAPIConfig {
    static let apiKey = "fa8b3df74d4042b9aa7135114252304"
    static let defaultCoordinates = Coordinates(latitude: 55.7558, longitude: 37.6173)
    static let forecastDays = 3
    static let cacheTTL: TimeInterval = 60
}
