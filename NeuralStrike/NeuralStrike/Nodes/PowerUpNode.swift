//
//  PowerUpNode.swift
//  NeuralStrike
//
//  Power-up pickup node
//

import SpriteKit

class PowerUpNode: SKSpriteNode {
    // MARK: - Properties
    var type: PowerUpType
    
    private var rotationAngle: CGFloat = 0
    private var bobOffset: CGFloat = 0
    
    // MARK: - Initialization
    init(type: PowerUpType) {
        self.type = type
        super.init(texture: nil, color: .clear, size: CGSize(width: 30, height: 30))
        setupPowerUp()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Setup
    private func setupPowerUp() {
        // Create power-up visual
        let powerUpVisual = createPowerUpVisual()
        addChild(powerUpVisual)
        
        // Physics body
        physicsBody = SKPhysicsBody(circleOfRadius: 15)
        physicsBody?.categoryBitMask = GameConfig.PhysicsCategory.powerUp
        physicsBody?.collisionBitMask = GameConfig.PhysicsCategory.none
        physicsBody?.contactTestBitMask = GameConfig.PhysicsCategory.player
        physicsBody?.isDynamic = false
        
        // Start animation
        startAnimations()
    }
    
    private func createPowerUpVisual() -> SKNode {
        let container = SKNode()
        let color = SKColor(hex: type.colorHex) ?? .white
        
        // Outer glow ring
        let ring = SKShapeNode(circleOfRadius: 14)
        ring.fillColor = .clear
        ring.strokeColor = color.withAlphaComponent(0.5)
        ring.lineWidth = 2
        ring.glowWidth = 5
        container.addChild(ring)
        
        // Inner shape based on type
        let innerShape: SKShapeNode
        
        switch type {
        case .rapidFire:
            // Lightning bolt
            let path = CGMutablePath()
            path.move(to: CGPoint(x: -3, y: 10))
            path.addLine(to: CGPoint(x: 3, y: 0))
            path.addLine(to: CGPoint(x: -2, y: 0))
            path.addLine(to: CGPoint(x: 4, y: -10))
            path.addLine(to: CGPoint(x: -5, y: 5))
            path.addLine(to: CGPoint(x: 0, y: 5))
            path.closeSubpath()
            
            innerShape = SKShapeNode(path: path)
            innerShape.fillColor = color
            innerShape.strokeColor = .white
            
        case .tripleShot:
            // Three arrows
            let centerArrow = SKShapeNode(rectOf: CGSize(width: 4, height: 12))
            centerArrow.fillColor = color
            centerArrow.strokeColor = .clear
            centerArrow.position = CGPoint(x: 0, y: 0)
            container.addChild(centerArrow)
            
            let leftArrow = SKShapeNode(rectOf: CGSize(width: 3, height: 10))
            leftArrow.fillColor = color.withAlphaComponent(0.7)
            leftArrow.strokeColor = .clear
            leftArrow.position = CGPoint(x: -6, y: -2)
            leftArrow.zRotation = -0.3
            container.addChild(leftArrow)
            
            let rightArrow = SKShapeNode(rectOf: CGSize(width: 3, height: 10))
            rightArrow.fillColor = color.withAlphaComponent(0.7)
            rightArrow.strokeColor = .clear
            rightArrow.position = CGPoint(x: 6, y: -2)
            rightArrow.zRotation = 0.3
            container.addChild(rightArrow)
            
            return container
            
        case .shield:
            // Shield shape
            let path = CGMutablePath()
            path.move(to: CGPoint(x: 0, y: 10))
            path.addLine(to: CGPoint(x: -8, y: 5))
            path.addLine(to: CGPoint(x: -8, y: -5))
            path.addLine(to: CGPoint(x: 0, y: -10))
            path.addLine(to: CGPoint(x: 8, y: -5))
            path.addLine(to: CGPoint(x: 8, y: 5))
            path.closeSubpath()
            
            innerShape = SKShapeNode(path: path)
            innerShape.fillColor = color
            innerShape.strokeColor = .white
            
        case .healthBoost:
            // Heart
            let heart = createHeartShape(color: color)
            container.addChild(heart)
            return container
            
        case .speedBoost:
            // Speed arrows
            let arrow1 = SKShapeNode(rectOf: CGSize(width: 4, height: 12))
            arrow1.fillColor = color
            arrow1.strokeColor = .clear
            arrow1.position = CGPoint(x: -4, y: 0)
            container.addChild(arrow1)
            
            let arrow2 = SKShapeNode(rectOf: CGSize(width: 4, height: 12))
            arrow2.fillColor = color
            arrow2.strokeColor = .clear
            arrow2.position = CGPoint(x: 4, y: 0)
            container.addChild(arrow2)
            
            return container
        }
        
        innerShape.strokeColor = .white
        innerShape.lineWidth = 1
        innerShape.glowWidth = 8
        container.addChild(innerShape)
        
        // Icon label (optional, using SF Symbols in production)
        // For now, the shape identifies the power-up
        
        return container
    }
    
    private func createHeartShape(color: SKColor) -> SKShapeNode {
        let path = CGMutablePath()
        path.move(to: CGPoint(x: 0, y: -8))
        path.addCurve(to: CGPoint(x: -5, y: -3), 
                      control1: CGPoint(x: -3, y: -8), 
                      control2: CGPoint(x: -8, y: -6))
        path.addCurve(to: CGPoint(x: 0, y: 8), 
                      control1: CGPoint(x: -8, y: 5), 
                      control2: CGPoint(x: -3, y: 10))
        path.addCurve(to: CGPoint(x: 5, y: -3), 
                      control1: CGPoint(x: 3, y: 10), 
                      control2: CGPoint(x: 8, y: 5))
        path.addCurve(to: CGPoint(x: 0, y: -8), 
                      control1: CGPoint(x: 8, y: -6), 
                      control2: CGPoint(x: 3, y: -8))
        path.closeSubpath()
        
        let heart = SKShapeNode(path: path)
        heart.fillColor = color
        heart.strokeColor = .white
        heart.lineWidth = 1
        heart.glowWidth = 8
        return heart
    }
    
    // MARK: - Animations
    private func startAnimations() {
        // Rotation
        let rotate = SKAction.rotate(byAngle: .pi * 2, duration: 2)
        run(SKAction.repeatForever(rotate))
        
        // Bobbing up and down
        let bob = SKAction.sequence([
            SKAction.moveBy(x: 0, y: 5, duration: 0.5),
            SKAction.moveBy(x: 0, y: -10, duration: 1.0),
            SKAction.moveBy(x: 0, y: 5, duration: 0.5)
        ])
        run(SKAction.repeatForever(bob))
        
        // Pulsing glow
        let pulse = SKAction.sequence([
            SKAction.scale(to: 1.1, duration: 0.5),
            SKAction.scale(to: 0.9, duration: 0.5)
        ])
        run(SKAction.repeatForever(pulse))
    }
    
    // MARK: - Update
    func update() {
        // Additional update logic if needed
        // Animations are handled by SKActions
    }
    
    // MARK: - Cleanup
    func destroy() {
        removeFromParent()
    }
}
