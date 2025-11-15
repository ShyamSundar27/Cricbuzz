//
//  BaseParsingService.swift
//  Cricbuzz
//
//  Created by shyam-15059 on 27/07/25.
//


import Foundation

class BaseParsingService: ParsingService {
    private let decoder: JSONDecoder
    private let encoder: JSONEncoder
    
    init(decoder: JSONDecoder = JSONDecoder(), encoder: JSONEncoder = JSONEncoder()) {
        self.decoder = decoder
        self.encoder = encoder
        
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSSZ"
        decoder.dateDecodingStrategy = .formatted(dateFormatter)
        
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = .prettyPrinted
    }
    
    func decode<T: Decodable>(from data: Data) throws -> T {
        do {
            return try decoder.decode(T.self, from: data)
        } catch {
            throw ParsingError.decodingFailed(error)
        }
    }
    
    func encode<T: Encodable>(_ value: T) throws -> Data {
        do {
            return try encoder.encode(value)
        } catch {
            throw ParsingError.encodingFailed(error)
        }
    }
}
