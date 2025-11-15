//
//  NetworkService.swift
//  Cricbuzz
//
//  Created by shyam-15059 on 26/07/25.
//

import Foundation

protocol NetworkService {
        
    func fetch<T: Decodable>(from url: URL) async throws -> T
    
    func fetchData(from url: URL) async throws -> Data
    
    // NOTE: We can add further service dependency methods if needed  
    
}
