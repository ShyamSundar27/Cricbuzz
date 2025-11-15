//
//  BundleResourceService.swift
//  Cricbuzz
//
//  Created by shyam-15059 on 27/07/25.
//

import Foundation

protocol BundleResourceService {
    func loadJSON<T: Decodable>(_ type: T.Type, from filename: String, bundle: Bundle?) async throws -> T
    func loadData(from filename: String, withExtension ext: String?, bundle: Bundle?) async throws -> Data
    func resourceExists(filename: String, withExtension ext: String?, bundle: Bundle?) -> Bool
}
