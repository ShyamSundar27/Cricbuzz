//
//  TeamDataService.swift
//  Cricbuzz
//
//  Created by shyam-15059 on 27/07/25.
//

import Foundation

protocol TeamDataService {
    func fetchTeams() async throws -> BaseOutput<[Team]>
    func fetchTeamsFromRepo() async throws -> BaseOutput<[Team]>
}
