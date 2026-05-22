//
//  PowerUpType.swift
//  NeuralStrike
//
//  Power-up types and effects
//

import Foundation

enum PowerUpType: String, CaseIterable {
    case rapidFire = "Rapid Fire"
    case tripleShot = "Triple Shot"
    case shield = "Shield"
    case healthBoost = "Health Boost"
    case speedBoost = "Speed Boost"
    
    var iconName: String {
        switch self {
        case .rapidFire: return "bolt.fill"
        case .tripleShot: return "arrowtriangle.up.arrowtriangle.down.arrowtriangle.right"
        case .shield: return "shield.fill"
        case .healthBoost: return "heart.fill"
        case .speedBoost: return "gauge.high"
        }
    }
    
    var colorHex: String {
        switch self {
        case .rapidFire: return "#FFFF00"
        case .tripleShot: return "#FF00FF"
        case .shield: return "#0088FF"
        case .healthBoost: return "#00FF00"
        case .speedBoost: return "#FF8800"
        }
    }
    
    var duration: TimeInterval {
        switch self {
        case .rapidFire, .tripleShot, .speedBoost:
            return GameConfig.powerUpDuration
        case .shield:
            return GameConfig.shieldDuration
        case .healthBoost:
            return 0 // Instant effect
        }
    }
}

struct ActivePowerUp {
    let type: PowerUpType
    let expirationTime: TimeInterval
    
    var isActive: Bool {
        return expirationTime > Date().timeIntervalSinceReferenceDate
    }
    
    var timeRemaining: TimeInterval {
        return max(0, expirationTime - Date().timeIntervalSinceReferenceDate)
    }
}
