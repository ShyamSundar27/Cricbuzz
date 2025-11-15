//
//  MatchViewModel.swift
//  Cricbuzz
//
//  Created by shyam-15059 on 27/07/25.
//

import Foundation
import Combine

class MatchViewModel: ObservableObject {
    @Published private(set) var match: CricketMatch
    @Published var lastOutcome: DeliveryOutcome?
    @Published var lastOutcomeText: String = ""
    
    var targetStatus: String? {
        guard match.state.currentInningsNumber == 1,
              !match.state.isMatchComplete else {
            return nil
        }
        
        let target = match.state.innings[0].totalRuns + 1
        let currentRuns = match.state.innings[1].totalRuns
        let runsNeeded = max(0, target - currentRuns)
        let ballsLeft = match.rules.oversPerInnings * match.rules.ballsPerOver - 
        match.state.innings[1].totalBalls
        
        return "Target: \(target) | Need \(runsNeeded) in \(ballsLeft) balls"
    }
    
    init(home: Team, away: Team) {
        self.match = CricketMatch(home: home, away: away)
    }
    
    func playNextBall() {
        lastOutcome = match.playDelivery()
        lastOutcomeText = lastOutcome?.description ?? ""
    }
    
    var isMatchOver: Bool { match.state.isMatchComplete }
    
    var currentBattingTeam: Team {
        match.state.currentInningsNumber == 0 ? match.state.homeTeam : match.state.awayTeam
    }
    
    var scoreText: String {
        guard let innings = match.state.currentInnings else { return "" }
        return "\(innings.totalRuns)/\(innings.totalWickets)"
    }
    
    var overText: String {
        guard let innings = match.state.currentInnings else { return "" }
        return String(format: "%.1f", innings.oversCompleted)
    }
    
    var targetText: String? {
        guard match.state.currentInningsNumber == 1 else { return nil }
        let target = match.state.innings[0].totalRuns + 1
        let runsNeeded = target - match.state.innings[1].totalRuns
        let ballsLeft = match.rules.oversPerInnings * 6 - match.state.innings[1].totalBalls
        return "Target: \(target) | Need \(runsNeeded) in \(ballsLeft)"
    }
    
    var battingTeamName: String {
        match.state.currentInningsNumber == 0 ? 
        match.state.homeTeam.name : match.state.awayTeam.name
    }
    
    var bowlingTeamName: String {
        match.state.currentInningsNumber == 0 ? 
        match.state.awayTeam.name : match.state.homeTeam.name
    }
    
    var currentBowlerName: String {
        match.playerController.currentBowler?.name ?? "No bowler"
    }
    
}

extension DeliveryOutcome: CustomStringConvertible {
    var description: String {
        switch self {
        case .dotBall: return "Dot ball"
        case .runs(let r): return "\(r) run\(r == 1 ? "" : "s")"
        case .wicket: return "Wicket!"
        case .wide(let r): return "Wide + \(r) run\(r == 1 ? "" : "s")"
        case .noBall(let r): return "No ball + \(r) run\(r == 1 ? "" : "s")"
        }
    }
}
