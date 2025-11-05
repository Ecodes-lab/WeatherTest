//
//  WeatherService.swift
//  WeatherTest
//

import Foundation

class WeatherService: WeatherServiceProtocol {
    private let apiKey: String
    private let baseURL = "https://api.openweathermap.org/data/2.5/weather"
    private let networkService: NetworkServiceProtocol
    
    init(apiKey: String, networkService: NetworkServiceProtocol = URLSession.shared) {
        self.apiKey = apiKey
        self.networkService = networkService
    }
    
    func fetchWeather(for cityName: String) async -> Result<Weather, WeatherError> {
        guard !cityName.trimmingCharacters(in: .whitespaces).isEmpty else {
            return .failure(.invalidCity)
        }
        
        guard !apiKey.isEmpty else {
            return .failure(.apiKeyMissing)
        }
        
        guard var urlComponents = URLComponents(string: baseURL) else {
            return .failure(.networkError("Invalid URL"))
        }
        
        urlComponents.queryItems = [
            URLQueryItem(name: "q", value: cityName),
            URLQueryItem(name: "appid", value: apiKey),
            URLQueryItem(name: "units", value: "metric")
        ]
        
        guard let url = urlComponents.url else {
            return .failure(.networkError("Invalid URL components"))
        }
        
        do {
            let (data, response) = try await networkService.data(from: url)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                return .failure(.invalidResponse)
            }
            
            switch httpResponse.statusCode {
            case 200:
                break
            case 404:
                return .failure(.invalidCity)
            case 401:
                return .failure(.apiKeyMissing)
            default:
                return .failure(.networkError("HTTP \(httpResponse.statusCode)"))
            }
            
            let decoder = JSONDecoder()
            let weatherResponse = try decoder.decode(WeatherResponse.self, from: data)
            let weather = weatherResponse.toWeather()
            return .success(weather)
            
        } catch is DecodingError {
            return .failure(.invalidResponse)
        } catch {
            return .failure(.networkError(error.localizedDescription))
        }
    }
}

