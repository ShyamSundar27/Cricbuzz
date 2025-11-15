//
//  Innings.swift
//  Cricbuzz
//
//  Created by shyam-15059 on 27/07/25.
//

import Foundation

struct Innings {
    let number: Int
    let battingTeam: UUID
    let bowlingTeam: UUID
    var events: [BallEvent] = []
    
    var totalRuns: Int { events.reduce(0) { $0 + $1.outcome.runs } }
    var totalWickets: Int { events.filter { $0.outcome == .wicket }.count }
    var totalBalls: Int { events.filter { $0.outcome.consumesLegalDelivery }.count }
    var oversCompleted: Double {
        let fullOvers = totalBalls / 6
        let balls = totalBalls % 6
        return Double(fullOvers) + Double(balls) * 0.1
    }
}
