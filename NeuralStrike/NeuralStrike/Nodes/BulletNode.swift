//
//  BulletNode.swift
//  NeuralStrike
//
//  Projectile node for player and enemy bullets
//

import SpriteKit

class BulletNode: SKSpriteNode {
    // MARK: - Properties
    var isEnemy: Bool = false
    var damage: Int = 0
    var direction: CGVector = .zero
    var speed: CGFloat = 0
    
    private var velocity: CGVector = .zero
    
    // MARK: - Initialization
    init(isEnemy: Bool = false) {
        self.isEnemy = isEnemy
        super.init(texture: nil, color: .clear, size: CGSize(width: 8, height: 20))
        setupBullet()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Setup
    private func setupBullet() {
        // Create bullet visual
        let bulletVisual = createBulletVisual()
        addChild(bulletVisual)
        
        // Physics body
        physicsBody = SKPhysicsBody(rectangleOf: CGSize(width: 6, height: 16))
        physicsBody?.categoryBitMask = isEnemy ? 
            GameConfig.PhysicsCategory.enemyBullet : 
            GameConfig.PhysicsCategory.playerBullet
        physicsBody?.collisionBitMask = GameConfig.PhysicsCategory.none
        physicsBody?.contactTestBitMask = isEnemy ?
            GameConfig.PhysicsCategory.player :
            GameConfig.PhysicsCategory.enemy
        physicsBody?.isDynamic = true
        physicsBody?.usesPreciseCollisionDetection = true
        
        // Set properties based on type
        if isEnemy {
            damage = GameConfig.enemyBulletDamage
            speed = GameConfig.enemyBulletSpeed
        } else {
            damage = GameConfig.bulletDamage
            speed = GameConfig.bulletSpeed
        }
    }
    
    private func createBulletVisual() -> SKNode {
        let container = SKNode()
        
        if isEnemy {
            // Enemy bullet - red/orange, more angular
            let path = CGMutablePath()
            path.move(to: CGPoint(x: 0, y: 10))
            path.addLine(to: CGPoint(x: -4, y: -5))
            path.addLine(to: CGPoint(x: 0, y: -8))
            path.addLine(to: CGPoint(x: 4, y: -5))
            path.closeSubpath()
            
            let shape = SKShapeNode(path: path)
            shape.fillColor = SKColor(hex: GameConfig.particleColorEnemy) ?? .red
            shape.strokeColor = .white
            shape.lineWidth = 1
            shape.glowWidth = 8
            container.addChild(shape)
            
            // Inner core
            let core = SKShapeNode(circleOfRadius: 3)
            core.fillColor = .yellow
            core.strokeColor = .clear
            core.position = CGPoint(x: 0, y: 2)
            core.glowWidth = 5
            container.addChild(core)
        } else {
            // Player bullet - cyan/blue, sleek
            let path = CGMutablePath()
            path.move(to: CGPoint(x: 0, y: 10))
            path.addLine(to: CGPoint(x: -3, y: -3))
            path.addLine(to: CGPoint(x: 0, y: -6))
            path.addLine(to: CGPoint(x: 3, y: -3))
            path.closeSubpath()
            
            let shape = SKShapeNode(path: path)
            shape.fillColor = SKColor(hex: GameConfig.particleColorPlayer) ?? .cyan
            shape.strokeColor = .white
            shape.lineWidth = 1
            shape.glowWidth = 6
            container.addChild(shape)
            
            // Trail effect
            let trail = SKShapeNode(rectOf: CGSize(width: 4, height: 10))
            trail.fillColor = SKColor(hex: GameConfig.particleColorPlayer)?.withAlphaComponent(0.5)
            trail.strokeColor = .clear
            trail.position = CGPoint(x: 0, y: -8)
            container.addChild(trail)
        }
        
        return container
    }
    
    // MARK: - Reset (for pooling)
    func reset() {
        direction = CGVector(dx: 0, dy: isEnemy ? 1 : -1)
        isHidden = false
        alpha = 1.0
    }
    
    // MARK: - Update
    func update(deltaTime: TimeInterval = 0.016) {
        // Calculate velocity from direction
        velocity = CGVector(
            dx: direction.dx * speed,
            dy: direction.dy * (isEnemy ? speed : -speed)
        )
        
        // Move bullet
        position.x += velocity.dx * CGFloat(deltaTime)
        position.y += velocity.dy * CGFloat(deltaTime)
    }
    
    // MARK: - Cleanup
    func destroy() {
        removeFromParent()
    }
}
