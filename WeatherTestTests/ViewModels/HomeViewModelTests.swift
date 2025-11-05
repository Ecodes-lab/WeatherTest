//
//  HomeViewModelTests.swift
//  WeatherTestTests
//

import XCTest
import Combine
@testable import WeatherTest

class HomeViewModelTests: XCTestCase {
    var viewModel: HomeViewModel!
    var mockWeatherService: MockWeatherService!
    var mockStorageService: MockStorageService!
    var cancellables: Set<AnyCancellable>!
    
    override func setUp() {
        super.setUp()
        mockWeatherService = MockWeatherService()
        mockStorageService = MockStorageService()
        viewModel = HomeViewModel(
            weatherService: mockWeatherService,
            storageService: mockStorageService
        )
        cancellables = Set<AnyCancellable>()
    }
    
    override func tearDown() {
        cancellables = nil
        viewModel = nil
        mockWeatherService = nil
        mockStorageService = nil
        super.tearDown()
    }
    
    func testInitialState() {
        XCTAssertEqual(viewModel.cityName, "")
        XCTAssertFalse(viewModel.isLoading)
        XCTAssertNil(viewModel.errorMessage)
        XCTAssertNil(viewModel.weather)
    }
    
    func testLoadFavoriteCity() {
        let favoriteCity = "London"
        mockStorageService.saveFavoriteCity(favoriteCity)
        viewModel.loadFavoriteCity()
        XCTAssertEqual(viewModel.cityName, favoriteCity)
        XCTAssertTrue(mockStorageService.getFavoriteCityCalled)
    }
    
    func testSaveFavoriteCity() {
        let cityName = "Paris"
        viewModel.cityName = cityName
        viewModel.saveFavoriteCity()
        XCTAssertTrue(mockStorageService.saveFavoriteCityCalled)
        XCTAssertEqual(mockStorageService.getFavoriteCity(), cityName)
    }
    
    func testSaveFavoriteCityWithEmptyName() {
        viewModel.cityName = ""
        viewModel.saveFavoriteCity()
    }
    
    func testFetchWeatherSuccess() async {
        let expectedWeather = Weather(
            cityName: "London",
            temperature: 15.0,
            description: "Clear sky",
            conditionId: 800,
            humidity: 65,
            windSpeed: 5.5
        )
        mockWeatherService.mockWeather = expectedWeather
        viewModel.cityName = "London"
        
        let expectation = expectation(description: "Weather fetched")
        
        viewModel.$weather
            .dropFirst()
            .sink { weather in
                if weather != nil {
                    expectation.fulfill()
                }
            }
            .store(in: &cancellables)
        
        await viewModel.fetchWeather()
        await fulfillment(of: [expectation], timeout: 2.0)
        
        XCTAssertEqual(viewModel.weather?.cityName, expectedWeather.cityName)
        XCTAssertFalse(viewModel.isLoading)
        XCTAssertNil(viewModel.errorMessage)
        XCTAssertTrue(mockWeatherService.fetchWeatherCalled)
        XCTAssertEqual(mockWeatherService.lastCityName, "London")
    }
    
    func testFetchWeatherFailure() async {
        mockWeatherService.mockError = .invalidCity
        viewModel.cityName = "InvalidCity123"
        
        let expectation = expectation(description: "Error handled")
        
        viewModel.$errorMessage
            .dropFirst()
            .sink { errorMessage in
                if errorMessage != nil {
                    expectation.fulfill()
                }
            }
            .store(in: &cancellables)
        
        await viewModel.fetchWeather()
        await fulfillment(of: [expectation], timeout: 2.0)
        
        XCTAssertNotNil(viewModel.errorMessage)
        XCTAssertFalse(viewModel.isLoading)
        XCTAssertNil(viewModel.weather)
        XCTAssertTrue(mockWeatherService.fetchWeatherCalled)
    }
    
    func testFetchWeatherWithEmptyCity() async {
        viewModel.cityName = ""
        await viewModel.fetchWeather()
        XCTAssertNotNil(viewModel.errorMessage)
        XCTAssertFalse(mockWeatherService.fetchWeatherCalled)
    }
    
    func testLoadingState() async {
        let expectedWeather = Weather(
            cityName: "Tokyo",
            temperature: 20.0,
            description: "Cloudy",
            conditionId: 801,
            humidity: 70,
            windSpeed: 3.0
        )
        mockWeatherService.mockWeather = expectedWeather
        viewModel.cityName = "Tokyo"
        
        let fetchTask = Task {
            await viewModel.fetchWeather()
        }
        
        try? await Task.sleep(nanoseconds: 50_000_000)
        await fetchTask.value
        
        XCTAssertFalse(viewModel.isLoading)
    }
}

