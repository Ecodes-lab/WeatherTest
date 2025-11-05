//
//  StorageServiceTests.swift
//  WeatherTestTests
//

import XCTest
@testable import WeatherTest

class StorageServiceTests: XCTestCase {
    var storageService: StorageService!
    var testUserDefaults: UserDefaults!
    
    override func setUp() {
        super.setUp()
        testUserDefaults = UserDefaults(suiteName: "TestStorage")
        testUserDefaults?.removePersistentDomain(forName: "TestStorage")
        storageService = StorageService(userDefaults: testUserDefaults!)
    }
    
    override func tearDown() {
        testUserDefaults?.removePersistentDomain(forName: "TestStorage")
        storageService = nil
        testUserDefaults = nil
        super.tearDown()
    }
    
    func testSaveFavoriteCity() {
        let cityName = "London"
        storageService.saveFavoriteCity(cityName)
        let savedCity = storageService.getFavoriteCity()
        XCTAssertEqual(savedCity, cityName)
    }
    
    func testSaveFavoriteCityOverwritesPrevious() {
        let firstCity = "London"
        let secondCity = "Paris"
        storageService.saveFavoriteCity(firstCity)
        storageService.saveFavoriteCity(secondCity)
        let savedCity = storageService.getFavoriteCity()
        XCTAssertEqual(savedCity, secondCity)
        XCTAssertNotEqual(savedCity, firstCity)
    }
    
    func testGetFavoriteCityWhenExists() {
        let cityName = "Tokyo"
        storageService.saveFavoriteCity(cityName)
        let retrievedCity = storageService.getFavoriteCity()
        XCTAssertEqual(retrievedCity, cityName)
    }
    
    func testGetFavoriteCityWhenNoneExists() {
        let retrievedCity = storageService.getFavoriteCity()
        XCTAssertNil(retrievedCity)
    }
    
    func testClearFavoriteCity() {
        let cityName = "Berlin"
        storageService.saveFavoriteCity(cityName)
        XCTAssertNotNil(storageService.getFavoriteCity())
        storageService.clearFavoriteCity()
        XCTAssertNil(storageService.getFavoriteCity())
    }
    
    func testClearFavoriteCityWhenNoneExists() {
        storageService.clearFavoriteCity()
        XCTAssertNil(storageService.getFavoriteCity())
    }
}

