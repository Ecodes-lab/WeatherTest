//
//  DependencyContainer.swift
//  WeatherTest
//

import Foundation

class DependencyContainer {
    static let shared = DependencyContainer()
    
    lazy var weatherService: WeatherServiceProtocol = {
        let apiKey = "API_KEY"
        return WeatherService(apiKey: apiKey)
    }()
    
    lazy var storageService: StorageServiceProtocol = {
        return StorageService()
    }()
    
    func makeHomeViewModel() -> HomeViewModel {
        return HomeViewModel(
            weatherService: weatherService,
            storageService: storageService
        )
    }
    
    func makeWeatherDetailViewModel(weather: Weather) -> WeatherDetailViewModel {
        return WeatherDetailViewModel(weather: weather)
    }
    
    private init() {}
}

