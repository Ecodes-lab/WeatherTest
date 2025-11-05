//
//  WeatherResponse.swift
//  WeatherTest
//

import Foundation

struct WeatherResponse: Codable {
    let name: String
    let main: MainWeatherData
    let weather: [WeatherCondition]
    let wind: WindData
    
    func toWeather() -> Weather {
        // OpenWeatherMap returns temperature in Kelvin, convert to Celsius
        let temperatureCelsius = main.temp - 273.15
        
        return Weather(
            cityName: name,
            temperature: temperatureCelsius,
            description: weather.first?.description.capitalized ?? "Unknown",
            conditionId: weather.first?.id ?? 0,
            humidity: main.humidity,
            windSpeed: wind.speed
        )
    }
}

struct MainWeatherData: Codable {
    let temp: Double
    let humidity: Int
}

struct WeatherCondition: Codable {
    let id: Int
    let description: String
}

struct WindData: Codable {
    let speed: Double
}

