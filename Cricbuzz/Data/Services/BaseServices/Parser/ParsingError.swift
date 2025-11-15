//
//  ParsingError.swift
//  Cricbuzz
//
//  Created by shyam-15059 on 27/07/25.
//


import Foundation

enum ParsingError: LocalizedError {
    case invalidData
    case decodingFailed(Error)
    case encodingFailed(Error)
    
    var errorDescription: String? {
        switch self {
        case .invalidData:
            return "Invalid JSON data"
        case .decodingFailed(let error):
            return "JSON decoding failed: \(error.localizedDescription)"
        case .encodingFailed(let error):
            return "JSON encoding failed: \(error.localizedDescription)"
        }
    }
}
