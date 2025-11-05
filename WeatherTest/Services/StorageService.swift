//
//  StorageService.swift
//  WeatherTest
//

import Foundation

class StorageService: StorageServiceProtocol {
    private let userDefaults: UserDefaults
    private let favoriteCityKey = "FavoriteCity"
    
    init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
    }
    
    func saveFavoriteCity(_ cityName: String) {
        userDefaults.set(cityName, forKey: favoriteCityKey)
        userDefaults.synchronize()
    }
    
    func getFavoriteCity() -> String? {
        return userDefaults.string(forKey: favoriteCityKey)
    }
    
    func clearFavoriteCity() {
        userDefaults.removeObject(forKey: favoriteCityKey)
        userDefaults.synchronize()
    }
}

