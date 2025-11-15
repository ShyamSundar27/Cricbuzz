//
//  ScorecardViewModel.swift
//  Cricbuzz
//
//  Created by shyam-15059 on 27/07/25.
//

import Foundation

@MainActor
class ScorecardViewModel: ObservableObject {
    let scorecard: Scorecard
    let homeTeam: Team
    let awayTeam: Team
    
    init(scorecard: Scorecard, homeTeam: Team, awayTeam: Team) {
        self.scorecard = scorecard
        self.homeTeam = homeTeam
        self.awayTeam = awayTeam
    }
    
    var winnerText: String {
        guard let winnerId = scorecard.winnerTeamID else {
            return "Match Tied!"
        }
        
        let winnerName = winnerId == homeTeam.id ? homeTeam.name : awayTeam.name
        return "\(winnerName) wins by \(scorecard.marginOfVictory)"
    }
}
