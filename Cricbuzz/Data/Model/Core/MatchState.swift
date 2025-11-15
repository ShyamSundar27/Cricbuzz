//
//  MatchState.swift
//  Cricbuzz
//
//  Created by shyam-15059 on 27/07/25.
//

import Foundation

struct MatchState {
    let homeTeam: Team
    let awayTeam: Team
    var innings: [Innings] = []
    var currentInningsNumber = 0
    var isMatchComplete = false
    
    var currentInnings: Innings? {
        guard currentInningsNumber < innings.count else { return nil }
        return innings[currentInningsNumber]
    }
    
    var winner: Team? {
        guard isMatchComplete, innings.count == 2 else { return nil }
        
        let homeRuns = innings[0].totalRuns
        let awayRuns = innings[1].totalRuns
        
        if homeRuns > awayRuns {
            return homeTeam
        } else if awayRuns > homeRuns {
            return awayTeam
        }
        return nil // Tie
    }
    
    mutating func update(with event: BallEvent, rules: MatchRules) {
        if innings.count <= currentInningsNumber {
            innings.append(Innings(
                number: currentInningsNumber + 1,
                battingTeam: currentInningsNumber == 0 ? homeTeam.id : awayTeam.id,
                bowlingTeam: currentInningsNumber == 0 ? awayTeam.id : homeTeam.id
            ))
        }
        
        innings[currentInningsNumber].events.append(event)
        
        let currentInnings = innings[currentInningsNumber]
        let ballsRemaining = rules.oversPerInnings * rules.ballsPerOver - currentInnings.totalBalls
        let wicketsRemaining = rules.maxWickets - currentInnings.totalWickets
        
        if ballsRemaining <= 0 || wicketsRemaining <= 0 {
            if currentInningsNumber == 0 {
                currentInningsNumber = 1
            } else {
                isMatchComplete = true
            }
        }
    }
}
