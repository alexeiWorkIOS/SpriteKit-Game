//
//  EnemyType.swift
//  NeuralStrike
//
//  Enemy types and behaviors
//

import Foundation

enum EnemyType {
    case drone        // Basic enemy, moves straight down
    case hunter       // Follows player
    case shooter      // Stops and shoots
    case zigzag       // Moves in zigzag pattern
    case boss         // Boss enemy with multiple phases
    
    var baseHealth: Int {
        switch self {
        case .drone: return GameConfig.baseEnemyHealth
        case .hunter: return Int(Double(GameConfig.baseEnemyHealth) * 1.2)
        case .shooter: return Int(Double(GameConfig.baseEnemyHealth) * 1.5)
        case .zigzag: return Int(Double(GameConfig.baseEnemyHealth) * 1.1)
        case .boss: return GameConfig.bossHealth
        }
    }
    
    var baseSpeed: CGFloat {
        switch self {
        case .drone: return GameConfig.baseEnemySpeed
        case .hunter: return GameConfig.baseEnemySpeed * 1.3
        case .shooter: return GameConfig.baseEnemySpeed * 0.7
        case .zigzag: return GameConfig.baseEnemySpeed * 1.1
        case .boss: return GameConfig.bossMoveSpeed
        }
    }
    
    var fireRate: TimeInterval {
        switch self {
        case .drone: return GameConfig.baseEnemyFireRate * 1.5
        case .hunter: return GameConfig.baseEnemyFireRate
        case .shooter: return GameConfig.baseEnemyFireRate * 0.8
        case .zigzag: return GameConfig.baseEnemyFireRate * 1.2
        case .boss: return GameConfig.bossFireRate
        }
    }
    
    var scoreValue: Int {
        switch self {
        case .drone: return GameConfig.enemyBaseScore
        case .hunter: return Int(Double(GameConfig.enemyBaseScore) * 1.2)
        case .shooter: return Int(Double(GameConfig.enemyBaseScore) * 1.5)
        case .zigzag: return Int(Double(GameConfig.enemyBaseScore) * 1.3)
        case .boss: return GameConfig.bossScore
        }
    }
    
    var colorHex: String {
        switch self {
        case .drone: return "#FF0066"
        case .hunter: return "#FF3388"
        case .shooter: return "#FF66AA"
        case .zigzag: return "#FF99CC"
        case .boss: return GameConfig.particleColorBoss
        }
    }
    
    var size: CGSize {
        switch self {
        case .drone: return CGSize(width: 30, height: 30)
        case .hunter: return CGSize(width: 35, height: 35)
        case .shooter: return CGSize(width: 40, height: 40)
        case .zigzag: return CGSize(width: 32, height: 32)
        case .boss: return CGSize(width: 100, height: 100)
        }
    }
}

// MARK: - Enemy Behavior State
enum EnemyState {
    case spawning
    case moving
    case attacking
    case fleeing
    case dying
}

// MARK: - Boss Phase
enum BossPhase {
    case phase1       // Normal attacks
    case phase2       // Increased aggression (66% health)
    case phase3       // Desperate mode (33% health)
    case defeated
}
