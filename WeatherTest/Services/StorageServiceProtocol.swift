//
//  StorageServiceProtocol.swift
//  WeatherTest
//

import Foundation

protocol StorageServiceProtocol {
    func saveFavoriteCity(_ cityName: String)
    func getFavoriteCity() -> String?
    func clearFavoriteCity()
}

