//
//  CricketMatch.swift
//  Cricbuzz
//
//  Created by shyam-15059 on 27/07/25.
//

import Foundation

class CricketMatch: ObservableObject {
    @Published var state: MatchState
    let rules: MatchRules
    private let deliveryGenerator: DeliveryGenerator
    let playerController: PlayerController
    let scoreboard: ScoreboardManager
    
    private var currentOver: Int = 0
    private var ballsInCurrentOver: Int = 0
    
    init(home: Team, 
         away: Team,
         rules: MatchRules = MatchRules.defaultRules(),
         deliveryGenerator: DeliveryGenerator = RealisticDeliveryGenerator(),
         playerController: PlayerController? = nil,
         scoreboard: ScoreboardManager = ScoreboardManager()) {
        
        self.rules = rules
        self.deliveryGenerator = deliveryGenerator
        self.state = MatchState(homeTeam: home, awayTeam: away)
        
        let defaultPlayerController = PlayerController(
            battingTeam: home,
            bowlingTeam: away,
            players: Self.generatePlayers(for: [home, away])
        )
        
        self.playerController = playerController ?? defaultPlayerController
        self.scoreboard = scoreboard
    }
    
    func playDelivery() -> DeliveryOutcome? {
        guard !state.isMatchComplete else { return nil }
        guard let players = playerController.currentPlayers else { return nil }
        
        let outcome = deliveryGenerator.generateOutcome()
        
        if outcome.consumesLegalDelivery {
            ballsInCurrentOver += 1
            
            if ballsInCurrentOver >= rules.ballsPerOver {
                currentOver += 1
                ballsInCurrentOver = 0
                playerController.rotateBowler()
            }
        }
        
        let event = BallEvent(
            inningsNumber: state.currentInningsNumber + 1,
            over: currentOver,
            ballInOver: ballsInCurrentOver,
            batsman: players.striker,
            bowler: players.bowler,
            outcome: outcome
        )
        
        scoreboard.record(event)
        playerController.process(outcome)
        state.update(with: event, rules: rules)
        
        return outcome
    }
    
    private func updateMatchState(with event: BallEvent) {
        if state.innings.count <= state.currentInningsNumber {
            let battingTeam = state.currentInningsNumber == 0 ? state.homeTeam.id : state.awayTeam.id
            let bowlingTeam = state.currentInningsNumber == 0 ? state.awayTeam.id : state.homeTeam.id
            state.innings.append(Innings(
                number: state.currentInningsNumber + 1,
                battingTeam: battingTeam,
                bowlingTeam: bowlingTeam
            ))
        }
        
        state.innings[state.currentInningsNumber].events.append(event)
        
        checkForInningsCompletion()
    }
    
    private func checkForInningsCompletion() {
        let currentInnings = state.innings[state.currentInningsNumber]
        
        let wicketsRemaining = rules.maxWickets - currentInnings.totalWickets
        let ballsRemaining = rules.oversPerInnings * rules.ballsPerOver - currentInnings.totalBalls
        
        if wicketsRemaining <= 0 || ballsRemaining <= 0 {
            if state.currentInningsNumber == 0 {
                startSecondInnings()
            } else {
                state.isMatchComplete = true
            }
        }
        
        if state.currentInningsNumber == 1 && state.innings.count > 1 {
            let target = state.innings[0].totalRuns + 1
            let currentRuns = state.innings[1].totalRuns
            if currentRuns >= target {
                state.isMatchComplete = true
            }
        }
    }
    
    private func startSecondInnings() {
        state.currentInningsNumber = 1
        currentOver = 0
        ballsInCurrentOver = 0
        playerController.setupForNewInnings(
            battingTeam: state.awayTeam,
            bowlingTeam: state.homeTeam
        )
    }
    
    static func generatePlayers(for teams: [Team]) -> [UUID: Player] {
        var players = [UUID: Player]()
        for team in teams {
            for i in 1...6 {
                let player = Player(name: "\(team.name) Player \(i)", teamID: team.id)
                players[player.id] = player
            }
        }
        return players
    }
}
