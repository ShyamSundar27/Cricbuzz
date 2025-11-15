//
//  DeliveryGenerator.swift
//  Cricbuzz
//
//  Created by shyam-15059 on 27/07/25.
//

import Foundation

protocol DeliveryGenerator {
    func generateOutcome() -> DeliveryOutcome
}

class RealisticDeliveryGenerator: DeliveryGenerator {
    func generateOutcome() -> DeliveryOutcome {
        let rand = Int.random(in: 1...100)
        
        switch rand {
        case 1...30: return .dotBall
        case 31...50: return .runs(1)
        case 51...65: return .runs(2)
        case 66...75: return .runs(3)
        case 76...85: return .runs(4)
        case 86...90: return .runs(6)
        case 91...95: return .wicket
        case 96...98: return .wide(Int.random(in: 0...2))
        case 99...100: return .noBall(Int.random(in: 0...4))
        default: return .dotBall
        }
    }
}
