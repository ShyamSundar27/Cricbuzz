//
//  Team.swift
//  Cricbuzz
//
//  Created by shyam-15059 on 26/07/25.
//

import Foundation

class Team: Codable, Identifiable {
    let id: UUID = UUID()
    let name: String
    let flagURL: String
    
    enum CodingKeys: String, CodingKey {
        case name, flagURL
    }
    
    required init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        name = try container.decode(String.self, forKey: .name)
        flagURL = try container.decode(String.self, forKey: .flagURL)
    }
}
