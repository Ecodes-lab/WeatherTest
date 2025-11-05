//
//  WeatherDetailViewModel.swift
//  WeatherTest
//

import Foundation

class WeatherDetailViewModel {
    private let weather: Weather
    
    var cityNameText: String {
        return weather.cityName
    }
    
    var temperatureText: String {
        return weather.temperatureString
    }
    
    var descriptionText: String {
        return weather.description
    }
    
    var humidityText: String {
        return "Humidity: \(weather.humidity)%"
    }
    
    var windSpeedText: String {
        return "Wind Speed: \(String(format: "%.1f", weather.windSpeed)) m/s"
    }
    
    var iconName: String {
        return weather.iconName
    }
    
    init(weather: Weather) {
        self.weather = weather
    }
}

