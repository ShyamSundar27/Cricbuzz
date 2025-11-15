//
//  BallEvent.swift
//  Cricbuzz
//
//  Created by shyam-15059 on 27/07/25.
//

import UIKit

struct BallEvent: Identifiable, Hashable {
    let id = UUID()
    let inningsNumber: Int
    let over: Int
    let ballInOver: Int
    let batsman: Player
    let bowler: Player
    let outcome: DeliveryOutcome
    let timestamp: Date = Date()
}
