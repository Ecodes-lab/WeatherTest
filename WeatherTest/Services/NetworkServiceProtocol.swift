//
//  NetworkServiceProtocol.swift
//  WeatherTest
//

import Foundation

protocol NetworkServiceProtocol {
    func data(from url: URL) async throws -> (Data, URLResponse)
}

extension URLSession: NetworkServiceProtocol {}

