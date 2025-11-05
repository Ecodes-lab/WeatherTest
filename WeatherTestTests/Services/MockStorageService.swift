//
//  MockStorageService.swift
//  WeatherTestTests
//

import Foundation
@testable import WeatherTest

class MockStorageService: StorageServiceProtocol {
    private var favoriteCity: String?
    var saveFavoriteCityCalled = false
    var getFavoriteCityCalled = false
    var clearFavoriteCityCalled = false
    
    func saveFavoriteCity(_ cityName: String) {
        saveFavoriteCityCalled = true
        favoriteCity = cityName
    }
    
    func getFavoriteCity() -> String? {
        getFavoriteCityCalled = true
        return favoriteCity
    }
    
    func clearFavoriteCity() {
        clearFavoriteCityCalled = true
        favoriteCity = nil
    }
}

