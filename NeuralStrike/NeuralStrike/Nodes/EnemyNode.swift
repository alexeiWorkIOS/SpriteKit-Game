//
//  EnemyNode.swift
//  NeuralStrike
//
//  Enemy drone node with AI behaviors
//

import SpriteKit

class EnemyNode: SKSpriteNode {
    // MARK: - Properties
    var type: EnemyType
    var health: Int = 0
    var difficultyMultiplier: CGFloat = 1.0
    var currentState: EnemyState = .spawning
    
    // Movement
    private var velocity: CGVector = .zero
    private var zigzagOffset: CGFloat = 0
    private var timeSinceLastShot: TimeInterval = 0
    
    // Boss specific
    var bossPhase: BossPhase = .phase1
    private var bossHealthThreshold1: Int = 0
    private var bossHealthThreshold2: Int = 0
    
    // Visual
    private var glowNode: SKEmitterNode?
    
    // MARK: - Initialization
    init(type: EnemyType) {
        self.type = type
        super.init(texture: nil, color: .clear, size: type.size)
        setupNode()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Setup
    private func setupNode() {
        // Create enemy visual
        let enemyVisual = createEnemyVisual()
        addChild(enemyVisual)
        
        // Physics body
        physicsBody = SKPhysicsBody(rectangleOf: type.size)
        physicsBody?.categoryBitMask = GameConfig.PhysicsCategory.enemy
        physicsBody?.collisionBitMask = GameConfig.PhysicsCategory.none
        physicsBody?.contactTestBitMask = GameConfig.PhysicsCategory.player | 
                                          GameConfig.PhysicsCategory.playerBullet
        physicsBody?.isDynamic = true
        
        // Initialize health
        reset()
        
        // Add engine glow for boss
        if type == .boss {
            addBossGlow()
        }
    }
    
    private func createEnemyVisual() -> SKNode {
        let container = SKNode()
        let color = SKColor(hex: type.colorHex) ?? .red
        
        switch type {
        case .drone:
            // Simple diamond shape
            let path = CGMutablePath()
            path.move(to: CGPoint(x: 0, y: -15))
            path.addLine(to: CGPoint(x: -12, y: 0))
            path.addLine(to: CGPoint(x: 0, y: 10))
            path.addLine(to: CGPoint(x: 12, y: 0))
            path.closeSubpath()
            
            let shape = SKShapeNode(path: path)
            shape.fillColor = color
            shape.strokeColor = .white
            shape.lineWidth = 2
            shape.glowWidth = 8
            container.addChild(shape)
            
        case .hunter:
            // Arrow shape pointing down
            let path = CGMutablePath()
            path.move(to: CGPoint(x: 0, y: -17))
            path.addLine(to: CGPoint(x: -15, y: 10))
            path.addLine(to: CGPoint(x: 0, y: 5))
            path.addLine(to: CGPoint(x: 15, y: 10))
            path.closeSubpath()
            
            let shape = SKShapeNode(path: path)
            shape.fillColor = color
            shape.strokeColor = .white
            shape.lineWidth = 2
            shape.glowWidth = 8
            container.addChild(shape)
            
        case .shooter:
            // Square with corners
            let square = SKShapeNode(rectOf: CGSize(width: 30, height: 30), cornerRadius: 5)
            square.fillColor = color
            square.strokeColor = .white
            square.lineWidth = 3
            square.glowWidth = 10
            container.addChild(square)
            
            // Corner decorations
            for point in [CGPoint(x: -15, y: -15), CGPoint(x: 15, y: -15),
                         CGPoint(x: -15, y: 15), CGPoint(x: 15, y: 15)] {
                let dot = SKShapeNode(circleOfRadius: 4)
                dot.fillColor = .white
                dot.strokeColor = .clear
                dot.position = point
                dot.glowWidth = 3
                container.addChild(dot)
            }
            
        case .zigzag:
            // Hexagon
            let path = CGMutablePath()
            let radius: CGFloat = 16
            for i in 0..<6 {
                let angle = CGFloat(i) * .pi / 3
                let x = radius * cos(angle)
                let y = radius * sin(angle)
                if i == 0 {
                    path.move(to: CGPoint(x: x, y: y))
                } else {
                    path.addLine(to: CGPoint(x: x, y: y))
                }
            }
            path.closeSubpath()
            
            let shape = SKShapeNode(path: path)
            shape.fillColor = color
            shape.strokeColor = .white
            shape.lineWidth = 2
            shape.glowWidth = 8
            container.addChild(shape)
            
        case .boss:
            // Large circular core with rotating rings
            let core = SKShapeNode(circleOfRadius: 35)
            core.fillColor = color
            core.strokeColor = .white
            core.lineWidth = 4
            core.glowWidth = 20
            container.addChild(core)
            
            // Inner eye
            let eye = SKShapeNode(circleOfRadius: 15)
            eye.fillColor = .white
            eye.strokeColor = .clear
            eye.glowWidth = 10
            container.addChild(eye)
            
            // Rotating ring
            let ring = SKShapeNode(circleOfRadius: 45)
            ring.fillColor = .clear
            ring.strokeColor = color.withAlphaComponent(0.5)
            ring.lineWidth = 3
            container.addChild(ring)
            
            // Rotate the ring
            let rotate = SKAction.rotate(byAngle: .pi * 2, duration: 3)
            ring.run(SKAction.repeatForever(rotate))
        }
        
        return container
    }
    
    private func addBossGlow() {
        glowNode = SKEmitterNode(fileNamed: "BossAura")
        glowNode?.position = .zero
        glowNode?.targetNode = self
        addChild(glowNode ?? createDefaultBossAura())
    }
    
    private func createDefaultBossAura() -> SKEmitterNode {
        let emitter = SKEmitterNode()
        emitter.particleTexture = SKTexture(imageNamed: "spark")
        emitter.particleBirthRate = 30
        emitter.numParticlesToEmit = 0
        emitter.particleLifetime = 1.0
        emitter.particleSpeed = 20
        emitter.particleScale = 0.8
        emitter.particleColor = SKColor(hex: type.colorHex) ?? .orange
        emitter.particleColorBlendFactor = 1.0
        emitter.emissionAngle = 0
        emitter.emissionAngleRange = .pi * 2
        return emitter
    }
    
    // MARK: - Reset (for pooling)
    func reset() {
        health = Int(Double(type.baseHealth) * difficultyMultiplier)
        currentState = .spawning
        velocity = .zero
        timeSinceLastShot = 0
        zigzagOffset = 0
        
        if type == .boss {
            bossPhase = .phase1
            bossHealthThreshold1 = Int(Double(health) * 0.66)
            bossHealthThreshold2 = Int(Double(health) * 0.33)
        }
        
        alpha = 1.0
        isHidden = false
    }
    
    // MARK: - Update Loop
    func update(deltaTime: TimeInterval = 0.016, playerPosition: CGPoint? = nil) {
        guard currentState != .dying else { return }
        
        timeSinceLastShot += deltaTime
        
        switch type {
        case .drone:
            updateDrone(deltaTime: deltaTime)
        case .hunter:
            updateHunter(deltaTime: deltaTime, playerPosition: playerPosition)
        case .shooter:
            updateShooter(deltaTime: deltaTime, playerPosition: playerPosition)
        case .zigzag:
            updateZigZag(deltaTime: deltaTime)
        case .boss:
            updateBoss(deltaTime: deltaTime, playerPosition: playerPosition)
        }
    }
    
    private func updateDrone(deltaTime: TimeInterval) {
        // Move straight down
        position.y -= type.baseSpeed * CGFloat(deltaTime) * difficultyMultiplier
    }
    
    private func updateHunter(deltaTime: TimeInterval, playerPosition: CGPoint?) {
        guard let playerPos = playerPosition else {
            position.y -= type.baseSpeed * CGFloat(deltaTime) * difficultyMultiplier
            return
        }
        
        // Move towards player
        let dx = playerPos.x - position.x
        let dy = playerPos.y - position.y
        let distance = sqrt(dx * dx + dy * dy)
        
        if distance > 0 {
            velocity.dx = (dx / distance) * type.baseSpeed * difficultyMultiplier
            velocity.dy = (dy / distance) * type.baseSpeed * 0.5 * difficultyMultiplier
        }
        
        position.x += velocity.dx * CGFloat(deltaTime)
        position.y -= abs(velocity.dy) * CGFloat(deltaTime)
    }
    
    private func updateShooter(deltaTime: TimeInterval, playerPosition: CGPoint?) {
        // Move slowly down, stop to shoot
        if position.y > UIScreen.main.bounds.height * 0.7 {
            position.y -= type.baseSpeed * 0.5 * CGFloat(deltaTime) * difficultyMultiplier
        }
    }
    
    private func updateZigZag(deltaTime: TimeInterval) {
        // Zigzag movement
        zigzagOffset += deltaTime * 3
        let horizontalOffset = sin(zigzagOffset) * 50
        
        position.x += horizontalOffset * CGFloat(deltaTime)
        position.y -= type.baseSpeed * CGFloat(deltaTime) * difficultyMultiplier
    }
    
    private func updateBoss(deltaTime: TimeInterval, playerPosition: CGPoint?) {
        // Boss movement pattern
        zigzagOffset += deltaTime * 2
        position.x = UIScreen.main.bounds.midX + sin(zigzagOffset) * 200
        
        // Slowly move down to upper third of screen
        if position.y > UIScreen.main.bounds.height * 0.3 {
            position.y -= type.baseSpeed * 0.3 * CGFloat(deltaTime)
        }
        
        // Check phase transitions
        if health <= bossHealthThreshold2 && bossPhase == .phase2 {
            bossPhase = .phase3
        } else if health <= bossHealthThreshold1 && bossPhase == .phase1 {
            bossPhase = .phase2
        }
    }
    
    // MARK: - Shooting
    func canShoot() -> Bool {
        return timeSinceLastShot >= type.fireRate / difficultyMultiplier
    }
    
    func resetShootTimer() {
        timeSinceLastShot = 0
    }
    
    func getShootDirection(towards playerPosition: CGPoint?) -> CGVector {
        guard let playerPos = playerPosition else {
            return CGVector(dx: 0, dy: 1)
        }
        
        let dx = playerPos.x - position.x
        let dy = playerPos.y - position.y
        let distance = sqrt(dx * dx + dy * dy)
        
        if distance > 0 {
            return CGVector(dx: dx / distance, dy: dy / distance)
        }
        return CGVector(dx: 0, dy: 1)
    }
    
    // MARK: - Damage
    func takeDamage(_ amount: Int) {
        health -= amount
        
        // Flash effect
        let flash = SKAction.sequence([
            SKAction.fadeAlpha(to: 0.5, duration: 0.05),
            SKAction.fadeAlpha(to: 1.0, duration: 0.05)
        ])
        run(flash)
        
        if health <= 0 {
            currentState = .dying
        }
    }
    
    // MARK: - Cleanup
    func destroy() {
        removeFromParent()
    }
}
