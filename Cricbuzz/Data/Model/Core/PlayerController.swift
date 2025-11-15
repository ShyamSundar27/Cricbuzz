//
//  PlayerController.swift
//  Cricbuzz
//
//  Created by shyam-15059 on 27/07/25.
//

import Foundation

class PlayerController {
    private var allPlayers: [UUID: Player]
    private var battingOrder: [Player] = []
    private var bowlingOrder: [Player] = []
    private var currentBatsmen: (striker: Player, nonStriker: Player)?
    private var nextBatsmanIndex = 0
    private var ballsBowledThisOver = 0
    
    var currentBowler: Player?
    var currentPlayers: (striker: Player, nonStriker: Player, bowler: Player)? {
        guard let batsmen = currentBatsmen, let bowler = currentBowler else { return nil }
        return (batsmen.striker, batsmen.nonStriker, bowler)
    }
    
    init(battingTeam: Team, bowlingTeam: Team, players: [UUID: Player]) {
        self.allPlayers = players
        setupForNewInnings(battingTeam: battingTeam, bowlingTeam: bowlingTeam)
    }
    
    func setupForNewInnings(battingTeam: Team, bowlingTeam: Team) {
        battingOrder = allPlayers.values
            .filter { $0.teamID == battingTeam.id }
            .shuffled()
        
        bowlingOrder = allPlayers.values
            .filter { $0.teamID == bowlingTeam.id }
            .shuffled()
        
        guard battingOrder.count >= 2 else { return }
        currentBatsmen = (battingOrder[0], battingOrder[1])
        currentBowler = bowlingOrder.first
        nextBatsmanIndex = 2
        ballsBowledThisOver = 0
    }
    
    func process(_ outcome: DeliveryOutcome) {
        if case .wicket = outcome {
            handleWicket()
        }
        
        if outcome.consumesLegalDelivery && outcome.runs % 2 == 1 {
            swapStriker()
        }
        
        if outcome.consumesLegalDelivery {
            ballsBowledThisOver += 1
            
            if ballsBowledThisOver >= 6 {
                rotateBowler()
                ballsBowledThisOver = 0
                swapStriker()
            }
        }
    }
    
    private func handleWicket() {
        guard nextBatsmanIndex < battingOrder.count else {
            currentBatsmen = nil
            return
        }
        
        currentBatsmen?.striker = battingOrder[nextBatsmanIndex]
        nextBatsmanIndex += 1
    }
    
    private func swapStriker() {
        guard var batsmen = currentBatsmen else { return }
        swap(&batsmen.striker, &batsmen.nonStriker)
        currentBatsmen = batsmen
    }
    
    func rotateBowler() {
        guard let currentIndex = bowlingOrder.firstIndex(where: { $0.id == currentBowler?.id }) else { return }
        let nextIndex = (currentIndex + 1) % bowlingOrder.count
        currentBowler = bowlingOrder[nextIndex]
    }
}
