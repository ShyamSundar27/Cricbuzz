//
//  TeamRepoService.swift
//  Cricbuzz
//
//  Created by shyam-15059 on 27/07/25.
//

import Foundation

class TeamRepoService: RepositoryService {
    
    let fileName: String 
    let jsonService: ParsingService = BaseParsingService()
    
    init(fileName: String) {
        self.fileName = fileName
    }
    
    func fetch<T>() async throws -> T where T : Decodable {
        guard let url = Bundle.main.url(forResource: "teams", withExtension: "json") else {
            throw ParsingError.invalidData
        }
        
        do {
            let data = try Data(contentsOf: url)
            return try jsonService.decode(from: data)
        } catch {
            if error is ParsingError {
                throw error
            }
            throw ParsingError.invalidData
        }
    }
    
}
