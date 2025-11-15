//
//  DeliveryOutcome.swift
//  Cricbuzz
//
//  Created by shyam-15059 on 26/07/25.
//


import Foundation

enum DeliveryOutcome: Codable, Hashable {
    
    case dotBall
    case runs(Int)
    case wicket
    case wide(Int)
    case noBall(Int)
    
    var runs: Int {
        switch self {
        case .dotBall, .wicket: return 0
        case .runs(let r): return r
        case .wide(let r): return r + 1 // Wide + runs
        case .noBall(let r): return r + 1 // No ball + runs
        }
    }
    
    var consumesLegalDelivery: Bool {
        switch self {
        case .dotBall, .runs, .wicket: return true
        case .wide, .noBall: return false // Extra balls
        }
    }
    
    var displayText: String {
        switch self {
        case .dotBall: return "Dot Ball (0 runs)"
        case .runs(let r): return "\(r) Run\(r == 1 ? "" : "s")"
        case .wicket: return "WICKET!"
        case .wide(let r): return "Wide + \(r) run\(r == 1 ? "" : "s")"
        case .noBall(let r): return "No Ball + \(r) run\(r == 1 ? "" : "s")"
        }
    }
    
    static func random() -> DeliveryOutcome {
        let rand = Int.random(in: 1...100)
        
        switch rand {
        case 1...30: return .dotBall
        case 31...50: return .runs(1)
        case 51...65: return .runs(2)
        case 66...75: return .runs(3)
        case 76...85: return .runs(4)
        case 86...90: return .runs(6)
        case 91...95: return .wicket
        case 96...98: return .wide([0,1,2,3,4].randomElement() ?? 0)
        case 99...100: return .noBall([0,1,2,3,4,6].randomElement() ?? 0)
        default: return .dotBall
            
        }
    }
    
}
