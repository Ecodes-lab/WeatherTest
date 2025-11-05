//
//  HomeViewModel.swift
//  WeatherTest
//

import Foundation
import Combine

class HomeViewModel {
    @Published var cityName: String = ""
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    @Published var weather: Weather?
    
    private let weatherService: WeatherServiceProtocol
    private let storageService: StorageServiceProtocol
    
    init(weatherService: WeatherServiceProtocol, storageService: StorageServiceProtocol) {
        self.weatherService = weatherService
        self.storageService = storageService
        loadFavoriteCity()
    }
    
    func loadFavoriteCity() {
        if let favoriteCity = storageService.getFavoriteCity() {
            cityName = favoriteCity
        }
    }
    
    func saveFavoriteCity() {
        guard !cityName.trimmingCharacters(in: .whitespaces).isEmpty else {
            return
        }
        storageService.saveFavoriteCity(cityName)
    }
    
    @MainActor
    func fetchWeather() async {
        errorMessage = nil
        
        guard !cityName.trimmingCharacters(in: .whitespaces).isEmpty else {
            errorMessage = "Please enter a city name"
            return
        }
        
        isLoading = true
        let result = await weatherService.fetchWeather(for: cityName)
        isLoading = false
        
        switch result {
        case .success(let weather):
            self.weather = weather
        case .failure(let error):
            errorMessage = error.errorDescription
        }
    }
}

