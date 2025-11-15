//
//  BaseNetworkService.swift
//  Cricbuzz
//
//  Created by shyam-15059 on 27/07/25.
//


import Foundation

class BaseNetworkService: NetworkService {
    private let session: URLSession
    private let timeout: TimeInterval
    private let jsonService: ParsingService
    
    init(
        session: URLSession = .shared, 
        timeout: TimeInterval = 30.0,
        jsonService: ParsingService = BaseParsingService()
    ) {
        self.session = session
        self.timeout = timeout
        self.jsonService = jsonService
    }
    
    func fetchData(from url: URL) async throws -> Data {
        var request = URLRequest(url: url)
        request.timeoutInterval = timeout
        request.cachePolicy = .reloadIgnoringLocalCacheData
        
        do {
            let (data, response) = try await session.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw NetworkError.invalidResponse
            }
            
            guard 200...299 ~= httpResponse.statusCode else {
                throw NetworkError.httpError(httpResponse.statusCode)
            }
            
            return data
            
        } catch {
            if error is URLError {
                throw NetworkError.networkError(error)
            }
            throw error
        }
    }
    
    func fetch<T: Decodable>(from url: URL) async throws -> T {
        let data = try await fetchData(from: url)
        return try jsonService.decode(from: data)
    }
    
}
