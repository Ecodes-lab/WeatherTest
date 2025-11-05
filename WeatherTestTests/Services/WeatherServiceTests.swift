//
//  WeatherServiceTests.swift
//  WeatherTestTests
//

import XCTest
@testable import WeatherTest

class WeatherServiceTests: XCTestCase {
    var weatherService: WeatherService!
    var mockNetworkService: MockNetworkService!
    
    override func setUp() {
        super.setUp()
        mockNetworkService = MockNetworkService()
        weatherService = WeatherService(apiKey: "test_api_key", networkService: mockNetworkService)
    }
    
    override func tearDown() {
        weatherService = nil
        mockNetworkService = nil
        super.tearDown()
    }
    
    func testFetchWeatherSuccess() async {
        let jsonResponse = """
        {
            "name": "London",
            "main": {
                "temp": 288.15,
                "humidity": 65
            },
            "weather": [{
                "id": 800,
                "description": "clear sky"
            }],
            "wind": {
                "speed": 5.5
            }
        }
        """
        
        mockNetworkService.mockData = jsonResponse.data(using: .utf8)
        mockNetworkService.mockResponse = HTTPURLResponse(
            url: URL(string: "https://api.openweathermap.org")!,
            statusCode: 200,
            httpVersion: nil,
            headerFields: nil
        )
        
        let result = await weatherService.fetchWeather(for: "London")
        
        switch result {
        case .success(let weather):
            XCTAssertEqual(weather.cityName, "London")
            XCTAssertEqual(weather.temperature, 15.0, accuracy: 0.1)
            XCTAssertEqual(weather.description, "Clear Sky")
            XCTAssertEqual(weather.humidity, 65)
            XCTAssertEqual(weather.windSpeed, 5.5)
            
        case .failure(let error):
            XCTFail("Expected success, got error: \(error)")
        }
    }
    
    func testFetchWeatherWithEmptyCity() async {
        let result = await weatherService.fetchWeather(for: "")
        
        switch result {
        case .success:
            XCTFail("Expected error, got success")
            
        case .failure(let error):
            XCTAssertEqual(error, .invalidCity)
        }
    }
    
    func testFetchWeatherWith404Response() async {
        mockNetworkService.mockResponse = HTTPURLResponse(
            url: URL(string: "https://api.openweathermap.org")!,
            statusCode: 404,
            httpVersion: nil,
            headerFields: nil
        )
        
        let result = await weatherService.fetchWeather(for: "InvalidCity123")
        
        switch result {
        case .success:
            XCTFail("Expected error, got success")
            
        case .failure(let error):
            XCTAssertEqual(error, .invalidCity)
        }
    }
    
    func testFetchWeatherWithInvalidJSON() async {
        mockNetworkService.mockData = "invalid json".data(using: .utf8)
        mockNetworkService.mockResponse = HTTPURLResponse(
            url: URL(string: "https://api.openweathermap.org")!,
            statusCode: 200,
            httpVersion: nil,
            headerFields: nil
        )
        
        let result = await weatherService.fetchWeather(for: "London")
        
        switch result {
        case .success:
            XCTFail("Expected error, got success")
            
        case .failure(let error):
            XCTAssertTrue(error == .invalidResponse || error.localizedDescription.contains("parse"))
        }
    }
}

class MockNetworkService: NetworkServiceProtocol {
    var mockData: Data?
    var mockResponse: URLResponse?
    var mockError: Error?
    
    func data(from url: URL) async throws -> (Data, URLResponse) {
        try await Task.sleep(nanoseconds: 50_000_000)
        
        if let mockError = mockError {
            throw mockError
        }
        
        let data = mockData ?? Data()
        let response = mockResponse ?? HTTPURLResponse(
            url: url,
            statusCode: 200,
            httpVersion: nil,
            headerFields: nil
        )!
        
        return (data, response)
    }
}

