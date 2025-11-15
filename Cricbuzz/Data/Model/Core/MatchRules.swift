//
//  MatchRules.swift
//  Cricbuzz
//
//  Created by shyam-15059 on 27/07/25.
//

struct MatchRules {
    let oversPerInnings: Int
    let ballsPerOver: Int
    let maxWickets: Int
    let maxPlayers: Int
    
    static func defaultRules() -> MatchRules {
        return MatchRules(
            oversPerInnings: 2,
            ballsPerOver: 6,
            maxWickets: 3,
            maxPlayers: 6
        )
    }
    
    static func testRules() -> MatchRules {
        return MatchRules(
            oversPerInnings: 1,
            ballsPerOver: 3,
            maxWickets: 2,
            maxPlayers: 4
        )
    }
}
