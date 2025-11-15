//
//  Player.swift
//  Cricbuzz
//
//  Created by shyam-15059 on 26/07/25.
//

import Foundation

struct Player: Identifiable, Hashable {
    let id: UUID = UUID()
    let name: String
    let teamID: UUID
    
    init(name: String, teamID: UUID) {
        self.name = name
        self.teamID = teamID
    }
}
