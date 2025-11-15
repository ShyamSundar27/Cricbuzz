//
//  RepositoryService.swift
//  Cricbuzz
//
//  Created by shyam-15059 on 27/07/25.
//

import Foundation

protocol RepositoryService {
    
    func fetch<T: Decodable>() async throws -> T
    
    // NOTE: We can add further service dependency methods if needed  
    
}
