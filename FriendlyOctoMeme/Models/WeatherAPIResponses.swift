//
//  WeatherAPIResponses.swift
//  FriendlyOctoMeme
//
//  Created by CT4TuEI3 on 31.03.2026.
//

import Foundation

struct WeatherCurrentResponseDTO: Codable {
    let location: WeatherLocationDTO
    let current: WeatherCurrentDTO
}

struct WeatherForecastResponseDTO: Codable {
    let location: WeatherLocationDTO
    let current: WeatherCurrentDTO?
    let forecast: WeatherForecastDTO
}

struct WeatherLocationDTO: Codable {
    let name: String
    let region: String
    let country: String
    let localtime: String
}

struct WeatherCurrentDTO: Codable {
    let lastUpdated: String?
    let tempC: Double
    let feelslikeC: Double
    let isDay: Int?
    let condition: WeatherConditionDTO
    
    enum CodingKeys: String, CodingKey {
        case lastUpdated = "last_updated"
        case tempC = "temp_c"
        case feelslikeC = "feelslike_c"
        case isDay = "is_day"
        case condition
    }
}

struct WeatherConditionDTO: Codable {
    let text: String
    let icon: String
    let code: Int
}

struct WeatherForecastDTO: Codable {
    let forecastday: [WeatherForecastDayDTO]
}

struct WeatherForecastDayDTO: Codable {
    let date: String
    let day: WeatherDayDTO
    let hour: [WeatherHourDTO]
}

struct WeatherDayDTO: Codable {
    let maxTempC: Double
    let minTempC: Double
    let condition: WeatherConditionDTO
    
    enum CodingKeys: String, CodingKey {
        case maxTempC = "maxtemp_c"
        case minTempC = "mintemp_c"
        case condition
    }
}

struct WeatherHourDTO: Codable {
    let time: String
    let tempC: Double
    let condition: WeatherConditionDTO
    
    enum CodingKeys: String, CodingKey {
        case time
        case tempC = "temp_c"
        case condition
    }
}
