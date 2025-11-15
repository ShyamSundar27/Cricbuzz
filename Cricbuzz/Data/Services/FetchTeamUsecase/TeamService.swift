//
//  TeamService.swift
//  Cricbuzz
//
//  Created by shyam-15059 on 27/07/25.
//

import Foundation
import Combine

enum TeamCache {
    
    static let cache: NSCache<NSString, Team> = {
        let cache = NSCache<NSString, Team>()
        cache.totalCostLimit = 10 * 1024 * 1024
        return cache
    }()
    
}

class TeamService: TeamDataService {
    
    private let networkService: NetworkService
    private let repository: RepositoryService
    private let teamURL: URL
    
    init(
        networkService: NetworkService = BaseNetworkService(),
        repository: RepositoryService = TeamRepoService(fileName: "teams.json"),
        teamURL: URL = URL(string: "https://jsonkeeper.com/b/ZPFG")!
    ) {
        self.networkService = networkService
        self.repository = repository
        self.teamURL = teamURL
    }
    
    func fetchTeams() async throws -> BaseOutput<[Team]> {
        
        do {
            let teams: [Team] = try await networkService.fetch(from: teamURL)
            
            return BaseOutput(source: .local, result:teams)
            
        } catch {
            
            do {
                return try await fetchTeamsFromRepo()
            } catch {
                throw error
            }
        }
    }
    
    func fetchTeamsFromRepo() async throws -> BaseOutput<[Team]> {
        return try await BaseOutput(source: .local, result: repository.fetch()) 
    }
    
}
