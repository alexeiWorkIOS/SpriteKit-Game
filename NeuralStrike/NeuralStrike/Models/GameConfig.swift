//
//  GameConfig.swift
//  NeuralStrike
//
//  Central configuration for game constants and settings
//

import Foundation
import CoreGraphics

struct GameConfig {
    // MARK: - Screen & Scene
    static let screenWidth: CGFloat = 1024
    static let screenHeight: CGFloat = 768
    
    // MARK: - Player
    static let playerSpeed: CGFloat = 300
    static let playerMaxHealth: Int = 100
    static let playerFireRate: TimeInterval = 0.15
    static let playerInvincibilityTime: TimeInterval = 2.0
    
    // MARK: - Bullets
    static let bulletSpeed: CGFloat = 500
    static let bulletDamage: Int = 10
    static let enemyBulletSpeed: CGFloat = 250
    static let enemyBulletDamage: Int = 15
    
    // MARK: - Enemies
    static let baseEnemyHealth: Int = 30
    static let baseEnemySpeed: CGFloat = 100
    static let baseEnemyFireRate: TimeInterval = 2.0
    static let spawnInterval: TimeInterval = 1.5
    
    // MARK: - Power-ups
    static let powerUpSpawnChance: CGFloat = 0.15
    static let powerUpDuration: TimeInterval = 10.0
    static let shieldDuration: TimeInterval = 8.0
    
    // MARK: - Waves
    static let enemiesPerWave: Int = 5
    static let waveIncreaseFactor: CGFloat = 1.2
    static let bossWaveInterval: Int = 5
    
    // MARK: - Boss
    static let bossHealth: Int = 500
    static let bossFireRate: TimeInterval = 1.0
    static let bossMoveSpeed: CGFloat = 80
    
    // MARK: - Scoring
    static let enemyBaseScore: Int = 100
    static let bossScore: Int = 1000
    static let waveBonus: Int = 500
    
    // MARK: - Visual
    static let particleColorPlayer = "#00FFFF"
    static let particleColorEnemy = "#FF0066"
    static let particleColorBoss = "#FF6600"
    static let particleColorPowerUp = "#00FF00"
    static let backgroundColor = "#0A0A12"
    
    // MARK: - Categories (Physics)
    struct PhysicsCategory {
        static let none: UInt32 = 0
        static let player: UInt32 = 0b1
        static let enemy: UInt32 = 0b10
        static let playerBullet: UInt32 = 0b100
        static let enemyBullet: UInt32 = 0b1000
        static let powerUp: UInt32 = 0b10000
        static let obstacle: UInt32 = 0b100000
    }
}
