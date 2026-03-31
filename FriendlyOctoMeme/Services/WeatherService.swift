//
//  WeatherService.swift
//  FriendlyOctoMeme
//
//  Created by CT4TuEI3 on 31.03.2026.
//

import Foundation

protocol WeatherServiceProtocol {
    func fetchCurrentWeather(coordinates: Coordinates,
                             completion: @escaping (Result<WeatherCurrentResponseDTO, Error>) -> Void)
    func fetchForecast(coordinates: Coordinates,
                       days: Int,
                       completion: @escaping (Result<WeatherForecastResponseDTO, Error>) -> Void)
}

final class WeatherService: WeatherServiceProtocol {
    
    private struct CacheEntry<T> {
        let value: T
        let timestamp: Date
    }
    
    private let apiKey: String
    private let urlSession: URLSession
    private let decoder: JSONDecoder
    
    private var currentCache: CacheEntry<WeatherCurrentResponseDTO>?
    private var forecastCache: CacheEntry<WeatherForecastResponseDTO>?
    
    init(apiKey: String,
         urlSession: URLSession,
         decoder: JSONDecoder = JSONDecoder()) {
        self.apiKey = apiKey
        self.urlSession = urlSession
        self.decoder = decoder
    }
    
    func fetchCurrentWeather(coordinates: Coordinates,
                             completion: @escaping (Result<WeatherCurrentResponseDTO, Error>) -> Void) {
        if let cached = currentCache, Date().timeIntervalSince(cached.timestamp) < WeatherAPIConfig.cacheTTL {
            DispatchQueue.main.async {
                completion(.success(cached.value))
            }
            return
        }
        
        do {
            let request = try makeCurrentRequest(coordinates: coordinates)
            perform(request: request) { [weak self] result in
                guard let self else { return }
                switch result {
                    case .success(let data):
                        do {
                            let decoded = try self.decoder.decode(WeatherCurrentResponseDTO.self, from: data)
                            self.currentCache = CacheEntry(value: decoded, timestamp: Date())
                            completion(.success(decoded))
                        } catch {
                            completion(.failure(WeatherServiceError.decoding(error)))
                        }
                    case .failure(let error):
                        completion(.failure(error))
                }
            }
        } catch {
            DispatchQueue.main.async {
                completion(.failure(error))
            }
        }
    }
    
    func fetchForecast(coordinates: Coordinates,
                       days: Int,
                       completion: @escaping (Result<WeatherForecastResponseDTO, Error>) -> Void) {
        if let cached = forecastCache, Date().timeIntervalSince(cached.timestamp) < WeatherAPIConfig.cacheTTL {
            DispatchQueue.main.async {
                completion(.success(cached.value))
            }
            return
        }
        
        do {
            let request = try makeForecastRequest(coordinates: coordinates, days: days)
            perform(request: request) { [weak self] result in
                guard let self else { return }
                switch result {
                    case .success(let data):
                        do {
                            let decoded = try self.decoder.decode(WeatherForecastResponseDTO.self, from: data)
                            self.forecastCache = CacheEntry(value: decoded, timestamp: Date())
                            completion(.success(decoded))
                        } catch {
                            completion(.failure(WeatherServiceError.decoding(error)))
                        }
                    case .failure(let error):
                        completion(.failure(error))
                }
            }
        } catch {
            DispatchQueue.main.async {
                completion(.failure(error))
            }
        }
    }
    
    private func perform(request: URLRequest,
                         completion: @escaping (Result<Data, Error>) -> Void) {
        urlSession.dataTask(with: request) { [weak self] data, response, error in
            if let error {
                DispatchQueue.main.async {
                    completion(.failure(WeatherServiceError.network(error)))
                }
                return
            }
            
            guard let httpResponse = response as? HTTPURLResponse else {
                DispatchQueue.main.async {
                    completion(.failure(WeatherServiceError.invalidResponse))
                }
                return
            }
            
            guard (200...299).contains(httpResponse.statusCode) else {
                DispatchQueue.main.async {
                    completion(.failure(WeatherServiceError.httpStatus(code: httpResponse.statusCode)))
                }
                return
            }
            
            guard let data, !data.isEmpty else {
                DispatchQueue.main.async {
                    completion(.failure(WeatherServiceError.emptyData))
                }
                return
            }
            
            guard self != nil else { return }
            DispatchQueue.main.async {
                completion(.success(data))
            }
        }.resume()
    }
    
    private func makeCurrentRequest(coordinates: Coordinates) throws -> URLRequest {
        var components = URLComponents()
        components.scheme = "http"
        components.host = "api.weatherapi.com"
        components.path = "/v1/current.json"
        components.queryItems = [
            URLQueryItem(name: "key", value: apiKey),
            URLQueryItem(name: "q", value: "\(coordinates.latitude),\(coordinates.longitude)")
        ]
        guard let url = components.url else { throw WeatherServiceError.invalidURL }
        return URLRequest(url: url)
    }
    
    private func makeForecastRequest(coordinates: Coordinates,
                                     days: Int) throws -> URLRequest {
        var components = URLComponents()
        components.scheme = "http"
        components.host = "api.weatherapi.com"
        components.path = "/v1/forecast.json"
        components.queryItems = [
            URLQueryItem(name: "key", value: apiKey),
            URLQueryItem(name: "q", value: "\(coordinates.latitude),\(coordinates.longitude)"),
            URLQueryItem(name: "days", value: "\(days)")
        ]
        guard let url = components.url else { throw WeatherServiceError.invalidURL }
        return URLRequest(url: url)
    }
}

enum WeatherServiceError: LocalizedError, Equatable {
    case invalidURL
    case invalidResponse
    case httpStatus(code: Int)
    case emptyData
    case network(Error)
    case decoding(Error)
    
    var errorDescription: String? {
        switch self {
            case .invalidURL:
                return "Failed to build request URL."
            case .invalidResponse:
                return "Invalid server response."
            case .httpStatus(let code):
                return "Server returned status code \(code)."
            case .emptyData:
                return "Server returned empty data."
            case .network(let error):
                return error.localizedDescription
            case .decoding:
                return "Failed to decode server response."
        }
    }
    
    static func == (lhs: WeatherServiceError, rhs: WeatherServiceError) -> Bool {
        switch (lhs, rhs) {
            case (.invalidURL, .invalidURL),
                (.invalidResponse, .invalidResponse),
                (.emptyData, .emptyData):
                return true
            case (.httpStatus(let l), .httpStatus(let r)):
                return l == r
            case (.network, .network),
                (.decoding, .decoding):
                return true
            default:
                return false
        }
    }
}
