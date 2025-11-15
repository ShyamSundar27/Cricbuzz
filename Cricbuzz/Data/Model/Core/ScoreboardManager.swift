//
//  ScoreboardManager.swift
//  Cricbuzz
//
//  Created by shyam-15059 on 27/07/25.
//

import Foundation

class ScoreboardManager {
    private(set) var currentInnings: Innings?
    
    func record(_ event: BallEvent) {
        currentInnings?.events.append(event)
    }
}
