//
//  Weather.swift
//  WeatherTest
//

import Foundation

struct Weather {
    let cityName: String
    let temperature: Double
    let description: String
    let conditionId: Int
    let humidity: Int
    let windSpeed: Double
    
    var temperatureString: String {
        return String(format: "%.1f°C", temperature)
    }
    
    var iconName: String {
        switch conditionId {
        case 200...232: return "cloud.bolt"
        case 300...321: return "cloud.drizzle"
        case 500...531: return "cloud.rain"
        case 600...622: return "cloud.snow"
        case 701...781: return "cloud.fog"
        case 800: return "sun.max"
        case 801...804: return "cloud"
        default: return "questionmark.circle"
        }
    }
}

