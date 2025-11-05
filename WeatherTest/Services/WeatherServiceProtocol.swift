//
//  WeatherServiceProtocol.swift
//  WeatherTest
//

import Foundation

protocol WeatherServiceProtocol {
    func fetchWeather(for cityName: String) async -> Result<Weather, WeatherError>
}

enum WeatherError: Equatable, LocalizedError {
    case invalidCity
    case networkError(String)
    case invalidResponse
    case apiKeyMissing
    
    var errorDescription: String? {
        switch self {
        case .invalidCity:
            return "Please enter a valid city name"
        case .networkError(let message):
            return "Network error: \(message)"
        case .invalidResponse:
            return "Unable to parse weather data"
        case .apiKeyMissing:
            return "API key is missing. Please configure your OpenWeatherMap API key."
        }
    }
}

