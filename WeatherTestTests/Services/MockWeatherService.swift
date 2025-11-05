//
//  MockWeatherService.swift
//  WeatherTestTests
//

import Foundation
@testable import WeatherTest

class MockWeatherService: WeatherServiceProtocol {
    var mockWeather: Weather?
    var mockError: WeatherError?
    var fetchWeatherCalled = false
    var lastCityName: String?
    
    func fetchWeather(for cityName: String) async -> Result<Weather, WeatherError> {
        fetchWeatherCalled = true
        lastCityName = cityName
        
        try? await Task.sleep(nanoseconds: 100_000_000)
        
        if let mockWeather = mockWeather {
            return .success(mockWeather)
        } else if let mockError = mockError {
            return .failure(mockError)
        } else {
            return .failure(.invalidCity)
        }
    }
}

