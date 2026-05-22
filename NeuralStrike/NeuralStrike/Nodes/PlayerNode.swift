//
//  PlayerNode.swift
//  NeuralStrike
//
//  Player spaceship node with movement, shooting, and power-ups
//

import SpriteKit
import Combine

class PlayerNode: SKSpriteNode {
    // MARK: - Properties
    var health: Int = GameConfig.playerMaxHealth
    var isInvincible: Bool = false
    var fireRate: TimeInterval = GameConfig.playerFireRate
    private var lastFireTime: TimeInterval = 0
    
    // Power-ups
    private var activePowerUps: [PowerUpType: ActivePowerUp] = [:]
    var hasTripleShot: Bool = false
    var hasRapidFire: Bool = false
    var hasShield: Bool = false
    var speedMultiplier: CGFloat = 1.0
    
    // Physics
    let physicsBodySize = CGSize(width: 40, height: 40)
    
    // Visual
    private var glowNode: SKEmitterNode?
    private var shieldNode: SKShapeNode?
    
    // MARK: - Initialization
    override init(texture: SKTexture?, color: SKColor, size: CGSize) {
        super.init(texture: texture, color: .clear, size: physicsBodySize)
        setupNode()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    convenience init() {
        self.init(texture: nil, color: .clear, size: CGSize.zero)
    }
    
    // MARK: - Setup
    private func setupNode() {
        // Create player ship shape
        let shipNode = createShipNode()
        addChild(shipNode)
        
        // Physics body
        physicsBody = SKPhysicsBody(rectangleOf: physicsBodySize)
        physicsBody?.categoryBitMask = GameConfig.PhysicsCategory.player
        physicsBody?.collisionBitMask = GameConfig.PhysicsCategory.none
        physicsBody?.contactTestBitMask = GameConfig.PhysicsCategory.enemy | 
                                          GameConfig.PhysicsCategory.enemyBullet |
                                          GameConfig.PhysicsCategory.powerUp
        physicsBody?.isDynamic = true
        physicsBody?.allowsRotation = false
        
        // Add engine glow
        addEngineGlow()
    }
    
    private func createShipNode() -> SKNode {
        let container = SKNode()
        
        // Main hull (triangle shape)
        let path = CGMutablePath()
        path.move(to: CGPoint(x: 0, y: 20))
        path.addLine(to: CGPoint(x: -15, y: -15))
        path.addLine(to: CGPoint(x: 0, y: -5))
        path.addLine(to: CGPoint(x: 15, y: -15))
        path.closeSubpath()
        
        let hull = SKShapeNode(path: path)
        hull.fillColor = SKColor(hex: GameConfig.particleColorPlayer) ?? .cyan
        hull.strokeColor = .white
        hull.lineWidth = 2
        hull.glowWidth = 10
        container.addChild(hull)
        
        // Cockpit
        let cockpit = SKShapeNode(circleOfRadius: 5)
        cockpit.fillColor = .white
        cockpit.strokeColor = .clear
        cockpit.position = CGPoint(x: 0, y: 5)
        cockpit.glowWidth = 5
        container.addChild(cockpit)
        
        return container
    }
    
    private func addEngineGlow() {
        glowNode = SKEmitterNode(fileNamed: "EngineTrail")
        glowNode?.position = CGPoint(x: 0, y: -18)
        glowNode?.targetNode = self
        addChild(glowNode ?? createDefaultEngineTrail())
    }
    
    private func createDefaultEngineTrail() -> SKEmitterNode {
        let emitter = SKEmitterNode()
        emitter.particleTexture = SKTexture(imageNamed: "spark")
        emitter.particleBirthRate = 50
        emitter.numParticlesToEmit = 0
        emitter.particleLifetime = 0.3
        emitter.particleSpeed = 30
        emitter.particleScale = 0.3
        emitter.particleColor = SKColor(hex: GameConfig.particleColorPlayer) ?? .cyan
        emitter.particleColorBlendFactor = 1.0
        emitter.emissionAngle = CGFloat.pi / 2
        emitter.emissionAngleRange = 0.2
        return emitter
    }
    
    // MARK: - Movement
    func move(with vector: CGVector, deltaTime: TimeInterval, bounds: CGRect) {
        let speed = GameConfig.playerSpeed * speedMultiplier
        let dx = vector.dx * speed * CGFloat(deltaTime)
        let dy = vector.dy * speed * CGFloat(deltaTime)
        
        position = CGPoint(
            x: max(bounds.minX + physicsBodySize.width/2, 
                   min(bounds.maxX - physicsBodySize.width/2, position.x + dx)),
            y: max(bounds.minY + physicsBodySize.height/2, 
                   min(bounds.maxY - physicsBodySize.height/2, position.y + dy))
        )
    }
    
    // MARK: - Shooting
    func shoot(currentTime: TimeInterval) -> Bool {
        let currentFireRate = hasRapidFire ? fireRate / 2 : fireRate
        
        guard currentTime - lastFireTime >= currentFireRate else {
            return false
        }
        
        lastFireTime = currentTime
        return true
    }
    
    func getShootDirection() -> CGVector {
        // Default: shoot upward
        return CGVector(dx: 0, dy: 1)
    }
    
    // MARK: - Power-Ups
    func activatePowerUp(_ type: PowerUpType) {
        switch type {
        case .rapidFire:
            activateTimedPowerUp(type)
            hasRapidFire = true
            
        case .tripleShot:
            activateTimedPowerUp(type)
            hasTripleShot = true
            
        case .shield:
            activateTimedPowerUp(type)
            hasShield = true
            showShield()
            
        case .healthBoost:
            health = min(health + 25, GameConfig.playerMaxHealth)
            
        case .speedBoost:
            activateTimedPowerUp(type)
            speedMultiplier = 1.5
        }
    }
    
    private func activateTimedPowerUp(_ type: PowerUpType) {
        let expiration = Date().timeIntervalSinceReferenceDate + type.duration
        activePowerUps[type] = ActivePowerUp(type: type, expirationTime: expiration)
    }
    
    func updatePowerUps() {
        for (type, powerUp) in activePowerUps {
            if !powerUp.isActive {
                deactivatePowerUp(type)
            }
        }
    }
    
    private func deactivatePowerUp(_ type: PowerUpType) {
        activePowerUps.removeValue(forKey: type)
        
        switch type {
        case .rapidFire:
            hasRapidFire = false
        case .tripleShot:
            hasTripleShot = false
        case .shield:
            hasShield = false
            hideShield()
        case .speedBoost:
            speedMultiplier = 1.0
        default:
            break
        }
    }
    
    // MARK: - Shield Visual
    private func showShield() {
        shieldNode = SKShapeNode(circleOfRadius: 30)
        shieldNode?.fillColor = .clear
        shieldNode?.strokeColor = SKColor(hex: GameConfig.particleColorPowerUp) ?? .green
        shieldNode?.lineWidth = 3
        shieldNode?.glowWidth = 5
        shieldNode?.position = .zero
        addChild(shieldNode!)
        
        // Pulsing animation
        let pulse = SKAction.sequence([
            SKAction.scale(to: 1.1, duration: 0.5),
            SKAction.scale(to: 0.9, duration: 0.5)
        ])
        shieldNode?.run(SKAction.repeatForever(pulse))
    }
    
    private func hideShield() {
        shieldNode?.removeFromParent()
        shieldNode = nil
    }
    
    // MARK: - Damage
    func takeDamage(_ amount: Int) {
        guard !isInvincible else { return }
        
        if hasShield {
            deactivatePowerUp(.shield)
            return
        }
        
        health -= amount
        
        if health <= 0 {
            // Player destroyed
        }
    }
    
    // MARK: - Invincibility
    func startInvincibility(duration: TimeInterval = GameConfig.playerInvincibilityTime) {
        isInvincible = true
        
        // Flash effect
        let flash = SKAction.sequence([
            SKAction.fadeAlpha(to: 0.3, duration: 0.1),
            SKAction.fadeAlpha(to: 1.0, duration: 0.1)
        ])
        run(SKAction.repeat(flash, count: Int(duration / 0.2)))
        
        DispatchQueue.main.asyncAfter(deadline: .now() + duration) { [weak self] in
            self?.isInvincible = false
            self?.alpha = 1.0
        }
    }
    
    // MARK: - Cleanup
    func destroy() {
        removeFromParent()
    }
}
