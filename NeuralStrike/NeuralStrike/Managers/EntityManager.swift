//
//  EntityManager.swift
//  NeuralStrike
//
//  Manages all game entities (player, enemies, bullets, power-ups)
//

import SpriteKit
import Combine

class EntityManager {
    // MARK: - Properties
    weak var scene: SKScene?
    
    var player: PlayerNode?
    private var enemies: [EnemyNode] = []
    private var bullets: [BulletNode] = []
    private var powerUps: [PowerUpNode] = []
    private var particles: [SKEmitterNode] = []
    
    // Entity pools for performance
    private var enemyPool: [EnemyNode] = []
    private var bulletPool: [BulletNode] = []
    
    // Combine publishers
    let enemyDefeated = PassthroughSubject<EnemyNode, Never>()
    let powerUpCollected = PassthroughSubject<PowerUpType, Never>()
    
    // MARK: - Initialization
    init(scene: SKScene) {
        self.scene = scene
    }
    
    // MARK: - Player Management
    func spawnPlayer(at position: CGPoint) {
        player = PlayerNode()
        player?.position = position
        scene?.addChild(player!)
    }
    
    func removePlayer() {
        player?.removeFromParent()
        player = nil
    }
    
    // MARK: - Enemy Management
    func spawnEnemy(type: EnemyType, at position: CGPoint, difficulty: CGFloat = 1.0) {
        let enemy: EnemyNode
        
        // Try to get from pool
        if let pooled = enemyPool.popLast() {
            enemy = pooled
            enemy.reset()
        } else {
            enemy = EnemyNode(type: type)
        }
        
        enemy.position = position
        enemy.difficultyMultiplier = difficulty
        scene?.addChild(enemy)
        enemies.append(enemy)
    }
    
    func spawnBoss(at position: CGPoint) {
        let boss = EnemyNode(type: .boss)
        boss.position = position
        scene?.addChild(boss)
        enemies.append(boss)
    }
    
    func removeEnemy(_ enemy: EnemyNode) {
        enemy.removeFromParent()
        enemies.removeAll { $0 === enemy }
        
        // Return to pool if not boss
        if enemy.type != .boss && enemyPool.count < 20 {
            enemyPool.append(enemy)
        }
        
        enemyDefeated.send(enemy)
    }
    
    func removeAllEnemies() {
        for enemy in enemies {
            enemy.removeFromParent()
        }
        enemies.removeAll()
    }
    
    // MARK: - Bullet Management
    func spawnBullet(from node: SKNode, direction: CGVector, isEnemy: Bool = false) {
        let bullet: BulletNode
        
        // Try to get from pool
        if let pooled = bulletPool.popLast() {
            bullet = pooled
            bullet.reset()
        } else {
            bullet = BulletNode(isEnemy: isEnemy)
        }
        
        bullet.position = node.position
        bullet.direction = direction
        scene?.addChild(bullet)
        bullets.append(bullet)
    }
    
    func spawnTripleShot(from node: SKNode, direction: CGVector, isEnemy: Bool = false) {
        // Center shot
        spawnBullet(from: node, direction: direction, isEnemy: isEnemy)
        
        // Left angled shot
        let leftAngle = atan2(direction.dy, direction.dx) - 0.2
        let leftDir = CGVector(dx: cos(leftAngle), dy: sin(leftAngle))
        spawnBullet(from: node, direction: leftDir, isEnemy: isEnemy)
        
        // Right angled shot
        let rightAngle = atan2(direction.dy, direction.dx) + 0.2
        let rightDir = CGVector(dx: cos(rightAngle), dy: sin(rightAngle))
        spawnBullet(from: node, direction: rightDir, isEnemy: isEnemy)
    }
    
    func removeBullet(_ bullet: BulletNode) {
        bullet.removeFromParent()
        bullets.removeAll { $0 === bullet }
        
        if bulletPool.count < 50 {
            bulletPool.append(bullet)
        }
    }
    
    func removeAllBullets() {
        for bullet in bullets {
            bullet.removeFromParent()
        }
        bullets.removeAll()
    }
    
    // MARK: - Power-Up Management
    func spawnPowerUp(at position: CGPoint, type: PowerUpType? = nil) {
        let powerUpType = type ?? PowerUpType.allCases.randomElement()!
        let powerUp = PowerUpNode(type: powerUpType)
        powerUp.position = position
        scene?.addChild(powerUp)
        powerUps.append(powerUp)
    }
    
    func collectPowerUp(_ powerUp: PowerUpNode) {
        powerUp.removeFromParent()
        powerUps.removeAll { $0 === powerUp }
        powerUpCollected.send(powerUp.type)
    }
    
    func removeAllPowerUps() {
        for powerUp in powerUps {
            powerUp.removeFromParent()
        }
        powerUps.removeAll()
    }
    
    // MARK: - Particle Effects
    func spawnExplosion(at position: CGPoint, color: String, scale: CGFloat = 1.0) {
        let emitter = SKEmitterNode(fileNamed: "Explosion") ?? createDefaultExplosion(color: color)
        emitter.position = position
        emitter.particleScale *= scale
        scene?.addChild(emitter)
        particles.append(emitter)
        
        // Auto-remove after animation
        let waitAction = SKAction.wait(forDuration: emitter.particleLifetime + emitter.particleLifetimeRange.upperBound)
        let removeAction = SKAction.removeFromParent()
        emitter.run(SKAction.sequence([waitAction, removeAction])) { [weak self] in
            self?.particles.removeAll { $0 === emitter }
        }
    }
    
    private func createDefaultExplosion(color: String) -> SKEmitterNode {
        let emitter = SKEmitterNode()
        emitter.particleTexture = SKTexture(imageNamed: "spark")
        emitter.particleBirthRate = 100
        emitter.numParticlesToEmit = 30
        emitter.particleLifetime = 0.5
        emitter.particleSpeed = 100
        emitter.particleSpeedRange = 50
        emitter.particleScale = 0.5
        emitter.particleColor = SKColor(hex: color) ?? .white
        emitter.particleColorBlendFactor = 1.0
        return emitter
    }
    
    // MARK: - Updates
    func update(_ currentTime: TimeInterval) {
        // Update enemies
        for enemy in enemies {
            enemy.update()
        }
        
        // Update bullets
        for bullet in bullets {
            bullet.update()
            
            // Remove off-screen bullets
            if !scene?.frame.contains(bullet.position) ?? true {
                removeBullet(bullet)
            }
        }
        
        // Update power-ups
        for powerUp in powerUps {
            powerUp.update()
        }
    }
    
    // MARK: - Cleanup
    func cleanup() {
        removeAllEnemies()
        removeAllBullets()
        removeAllPowerUps()
        removePlayer()
        
        for particle in particles {
            particle.removeFromParent()
        }
        particles.removeAll()
        
        enemyPool.removeAll()
        bulletPool.removeAll()
    }
    
    // MARK: - Query Methods
    func getEnemies() -> [EnemyNode] {
        return enemies
    }
    
    func getActiveBullets() -> [BulletNode] {
        return bullets
    }
}

// MARK: - Color Extension
extension SKColor {
    static func from(hex: String) -> SKColor? {
        var hexSanitized = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        hexSanitized = hexSanitized.replacingOccurrences(of: "#", with: "")
        
        var rgb: UInt64 = 0
        guard Scanner(string: hexSanitized).scanHexInt64(&rgb) else {
            return nil
        }
        
        let r = CGFloat((rgb & 0xFF0000) >> 16) / 255.0
        let g = CGFloat((rgb & 0x00FF00) >> 8) / 255.0
        let b = CGFloat(rgb & 0x0000FF) / 255.0
        
        return SKColor(red: r, green: g, blue: b, alpha: 1.0)
    }
}
