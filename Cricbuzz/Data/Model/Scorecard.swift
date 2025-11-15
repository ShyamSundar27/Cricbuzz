//
//  Scorecard.swift
//  Cricbuzz
//
//  Created by shyam-15059 on 27/07/25.
//

import Foundation

struct Scorecard: Identifiable {
    let id: UUID = UUID()
    let date: Date = Date()
    let homeTeam: UUID
    let awayTeam: UUID
    var homeInnings: Innings
    var awayInnings: Innings
    
    var winnerTeamID: UUID? {
        if awayInnings.totalRuns > homeInnings.totalRuns { 
            return awayTeam 
        }
        if homeInnings.totalRuns > awayInnings.totalRuns { 
            return homeTeam 
        }
        return nil // Tie
    }
    
    var marginOfVictory: String {
        guard let winner = winnerTeamID else { return "Match Tied" }
        
        if winner == homeTeam {
            return "\(homeInnings.totalRuns - awayInnings.totalRuns) runs"
        } else {
            let wicketsRemaining = 3 - awayInnings.totalWickets
            return "\(wicketsRemaining) wicket\(wicketsRemaining == 1 ? "" : "s")"
        }
    }
}
