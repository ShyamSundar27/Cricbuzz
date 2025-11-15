//
//  FetchTeamsUseCase.swift
//  Cricbuzz
//
//  Created by shyam-15059 on 27/07/25.
//

import Foundation

class FetchTeamsUseCase: BaseUseCase<BaseInput, BaseOutput<[Team]>> {
    private let teamService: TeamDataService
    
    init(teamService: TeamDataService = TeamService()) {
        self.teamService = teamService
    }
    
    
    override func performTask(params: BaseInput) async throws -> BaseOutput<[Team]> {
        switch params.source {
        case .local:
            return try await teamService.fetchTeamsFromRepo()
        case .remote:
            return try await teamService.fetchTeamsFromRepo()
        case .both:
            do {
                return try await teamService.fetchTeamsFromRepo()
            } catch {
                return try await teamService.fetchTeams()
            }
        case .either:
            return try await teamService.fetchTeamsFromRepo()
        }
    }
    
}
