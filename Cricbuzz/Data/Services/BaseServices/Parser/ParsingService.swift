//
//  ParsingService.swift
//  Cricbuzz
//
//  Created by shyam-15059 on 27/07/25.
//

import Foundation

protocol ParsingService {
    func decode<T: Decodable>(from data: Data) throws -> T
    func encode<T: Encodable>(_ value: T) throws -> Data
}
