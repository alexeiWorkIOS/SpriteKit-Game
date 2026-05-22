//
//  GameScene.swift
//  NeuralStrike
//
//  Main game scene - coordinates all game systems
//

import SpriteKit
import Combine

class GameScene: SKScene {
    // MARK: - Properties
    private var gameState: GameProgression!
    private var inputManager: InputManager!
    private var entityManager: EntityManager!
    
    private var lastUpdateTime: TimeInterval = 0
    private var deltaTime: TimeInterval = 0
    
    // UI Nodes
    private var scoreLabel: SKLabelNode!
    private var waveLabel: SKLabelNode!
    private var healthBar: SKShapeNode!
    private var healthFill: SKShapeNode!
    
    // Spawning
    private var timeSinceLastSpawn: TimeInterval = 0
    private var currentWaveInfo: WaveInfo?
    
    // MARK: - Scene Lifecycle
    override func didMove(to view: SKView) {
        super.didMove(to: view)
        
        setupScene()
        setupInput()
        setupUI()
        startGame()
    }
    
    // MARK: - Setup
    private func setupScene() {
        // Background color
        backgroundColor = SKColor(hex: GameConfig.backgroundColor) ?? .black
        
        // Physics
        physicsWorld.gravity = .zero
        physicsWorld.contactDelegate = self
        
        // Initialize managers
        gameState = GameProgression()
        inputManager = InputManager()
        entityManager = EntityManager(scene: self)
        
        // Subscribe to events
        subscribeToEvents()
    }
    
    private func setupInput() {
        // Keyboard input is handled through view
        // Mouse/touch input handled below
    }
    
    private func setupUI() {
        // Score label (top-left)
        scoreLabel = SKLabelNode(text: "Score: 0")
        scoreLabel.fontName = "Courier-Bold"
        scoreLabel.fontSize = 24
        scoreLabel.fontColor = .cyan
        scoreLabel.horizontalAlignmentMode = .left
        scoreLabel.position = CGPoint(x: -size.width/2 + 20, y: size.height/2 - 30)
        addChild(scoreLabel)
        
        // Wave label (top-center)
        waveLabel = SKLabelNode(text: "Wave 1")
        waveLabel.fontName = "Courier-Bold"
        waveLabel.fontSize = 28
        waveLabel.fontColor = .yellow
        waveLabel.position = CGPoint(x: 0, y: size.height/2 - 30)
        addChild(waveLabel)
        
        // Health bar (bottom-left)
        let barWidth: CGFloat = 150
        let barHeight: CGFloat = 20
        
        healthBar = SKShapeNode(rectOf: CGSize(width: barWidth, height: barHeight), cornerRadius: 3)
        healthBar.fillColor = .darkGray
        healthBar.strokeColor = .white
        healthBar.lineWidth = 2
        healthBar.position = CGPoint(x: -size.width/2 + 20 + barWidth/2, y: -size.height/2 + 40)
        addChild(healthBar)
        
        healthFill = SKShapeNode(rectOf: CGSize(width: barWidth - 4, height: barHeight - 4), cornerRadius: 2)
        healthFill.fillColor = .green
        healthFill.strokeColor = .clear
        healthFill.position = CGPoint(x: -2, y: 0)
        healthBar.addChild(healthFill)
    }
    
    private func subscribeToEvents() {
        // Enemy defeated
        entityManager.enemyDefeated
            .sink { [weak self] enemy in
                self?.handleEnemyDefeated(enemy)
            }
            .store(in: &subscriptions)
        
        // Power-up collected
        entityManager.powerUpCollected
            .sink { [weak self] powerUpType in
                self?.handlePowerUpCollected(powerUpType)
            }
            .store(in: &subscriptions)
        
        // Input changes
        inputManager.inputDidChange
            .sink { [weak self] _ in
                // Handle input state changes if needed
            }
            .store(in: &subscriptions)
    }
    
    private var subscriptions = Set<AnyCancellable>()
    
    // MARK: - Game Flow
    private func startGame() {
        gameState.startGame()
        
        // Spawn player
        entityManager.spawnPlayer(at: CGPoint(x: 0, y: -size.height/4))
        entityManager.player?.startInvincibility(duration: 2.0)
        
        // Start first wave
        startNextWave()
        
        // Play sound
        SoundManager.shared.playSound(SoundManager.Sounds.waveStart)
    }
    
    private func startNextWave() {
        currentWaveInfo = gameState.startNextWave()
        
        // Update UI
        waveLabel.text = "Wave \(currentWaveInfo!.waveNumber)"
        
        // Spawn enemies over time
        timeSinceLastSpawn = 0
        
        // Special boss wave announcement
        if currentWaveInfo!.hasBoss {
            showWaveAnnouncement("BOSS WARNING!")
            SoundManager.shared.playSound(SoundManager.Sounds.bossAppear)
        }
    }
    
    private func showWaveAnnouncement(_ text: String) {
        let announcement = SKLabelNode(text: text)
        announcement.fontName = "Courier-Bold"
        announcement.fontSize = 48
        announcement.fontColor = .red
        announcement.position = CGPoint(x: 0, y: 0)
        announcement.zRotation = -0.2
        announcement.alpha = 0
        
        let fadeIn = SKAction.fadeAlpha(to: 1.0, duration: 0.3)
        let wait = SKAction.wait(forDuration: 1.5)
        let fadeOut = SKAction.fadeAlpha(to: 0, duration: 0.3)
        let remove = SKAction.removeFromParent()
        
        announcement.run(SKAction.sequence([fadeIn, wait, fadeOut, remove]))
        addChild(announcement)
    }
    
    // MARK: - Update Loop
    override func update(_ currentTime: TimeInterval) {
        // Calculate delta time
        if lastUpdateTime == 0 {
            lastUpdateTime = currentTime
        }
        deltaTime = currentTime - lastUpdateTime
        lastUpdateTime = currentTime
        
        // Only update when playing
        guard gameState.currentState == .playing else { return }
        
        // Update managers
        entityManager.update(currentTime)
        
        // Handle input
        handleInput(deltaTime: deltaTime)
        
        // Update player
        entityManager.player?.updatePowerUps()
        
        // Handle shooting
        handleShooting(currentTime: currentTime)
        
        // Handle enemy shooting
        handleEnemyShooting(deltaTime: deltaTime)
        
        // Handle spawning
        handleSpawning(deltaTime: deltaTime)
        
        // Check wave completion
        checkWaveCompletion()
        
        // Update UI
        updateUI()
    }
    
    // MARK: - Input Handling
    private func handleInput(deltaTime: TimeInterval) {
        guard let player = entityManager.player else { return }
        
        // Movement
        let movementVector = inputManager.getMovementVector()
        player.move(with: movementVector, deltaTime: deltaTime, bounds: frame)
        
        // Mouse aiming/shooting
        if let targetPos = inputManager.targetPosition {
            // Could implement aiming towards mouse position here
        }
    }
    
    private func handleShooting(currentTime: TimeInterval) {
        guard let player = entityManager.player,
              inputManager.isFiring else { return }
        
        if player.shoot(currentTime: currentTime) {
            firePlayerBullet()
            SoundManager.shared.playSound(SoundManager.Sounds.playerShoot)
        }
    }
    
    private func firePlayerBullet() {
        guard let player = entityManager.player else { return }
        
        let direction = player.getShootDirection()
        
        if player.hasTripleShot {
            entityManager.spawnTripleShot(from: player, direction: direction, isEnemy: false)
        } else {
            entityManager.spawnBullet(from: player, direction: direction, isEnemy: false)
        }
    }
    
    private func handleEnemyShooting(deltaTime: TimeInterval) {
        let enemies = entityManager.getEnemies()
        
        for enemy in enemies {
            guard enemy.currentState != .dying else { continue }
            
            enemy.update(deltaTime: deltaTime, playerPosition: entityManager.player?.position)
            
            if enemy.canShoot() && shouldEnemyShoot(enemy) {
                let direction = enemy.getShootDirection(towards: entityManager.player?.position)
                entityManager.spawnBullet(from: enemy, direction: direction, isEnemy: true)
                enemy.resetShootTimer()
                
                if enemy.type == .boss {
                    SoundManager.shared.playSound(SoundManager.Sounds.enemyShoot)
                }
            }
        }
    }
    
    private func shouldEnemyShoot(_ enemy: EnemyNode) -> Bool {
        guard let player = entityManager.player else { return false }
        
        // Simple line of sight check
        let dx = player.position.x - enemy.position.x
        let dy = player.position.y - enemy.position.y
        
        // Only shoot if player is below enemy (for most enemies)
        return dy < 0 && abs(dx) < 200
    }
    
    private func handleSpawning(deltaTime: TimeInterval) {
        guard let waveInfo = currentWaveInfo else { return }
        
        if gameState.enemiesRemaining <= 0 && !gameState.isBossActive {
            return
        }
        
        timeSinceLastSpawn += deltaTime
        
        if timeSinceLastSpawn >= GameConfig.spawnInterval / waveInfo.difficultyMultiplier {
            timeSinceLastSpawn = 0
            spawnEnemy()
        }
    }
    
    private func spawnEnemy() {
        guard let waveInfo = currentWaveInfo else { return }
        
        // Boss spawning
        if waveInfo.hasBoss && gameState.isBossActive {
            // Don't spawn regular enemies while boss is alive
            return
        }
        
        // Spawn boss
        if waveInfo.hasBoss && !gameState.isBossActive && gameState.enemiesRemaining == waveInfo.enemyCount {
            let bossX = CGFloat.random(in: -size.width/4...size.width/4)
            entityManager.spawnBoss(at: CGPoint(x: bossX, y: size.height/2 - 100))
            gameState.isBossActive = true
            return
        }
        
        // Regular enemy spawning
        let enemyType = selectEnemyType()
        let x = CGFloat.random(in: -size.width/2 + 50...size.width/2 - 50)
        let y = size.height/2 - 50
        
        entityManager.spawnEnemy(
            type: enemyType,
            at: CGPoint(x: x, y: y),
            difficulty: waveInfo.difficultyMultiplier
        )
    }
    
    private func selectEnemyType() -> EnemyType {
        let waveNumber = currentWaveInfo?.waveNumber ?? 1
        
        // Unlock enemy types based on wave
        let availableTypes: [EnemyType]
        if waveNumber < 3 {
            availableTypes = [.drone]
        } else if waveNumber < 5 {
            availableTypes = [.drone, .hunter]
        } else if waveNumber < 7 {
            availableTypes = [.drone, .hunter, .zigzag]
        } else {
            availableTypes = [.drone, .hunter, .shooter, .zigzag]
        }
        
        // Weight towards easier enemies early in wave
        let weights = availableTypes.map { type -> Double in
            switch type {
            case .drone: return 0.4
            case .hunter: return 0.3
            case .shooter: return 0.15
            case .zigzag: return 0.15
            case .boss: return 0 // Never random spawn
            }
        }
        
        // Simple weighted random selection
        let totalWeight = weights.reduce(0, +)
        var random = Double.random(in: 0..<totalWeight)
        
        for (index, weight) in weights.enumerated() {
            random -= weight
            if random <= 0 {
                return availableTypes[index]
            }
        }
        
        return availableTypes.first ?? .drone
    }
    
    // MARK: - Collision & Events
    private func handleEnemyDefeated(_ enemy: EnemyNode) {
        // Add score
        gameState.enemyDefeated(isBoss: enemy.type == .boss)
        
        // Spawn explosion
        entityManager.spawnExplosion(
            at: enemy.position,
            color: enemy.type.colorHex,
            scale: enemy.type == .boss ? 3.0 : 1.0
        )
        
        // Chance to drop power-up
        if Double.random(in: 0...1) < GameConfig.powerUpSpawnChance || enemy.type == .boss {
            entityManager.spawnPowerUp(at: enemy.position)
        }
        
        // Play sound
        SoundManager.shared.playSound(SoundManager.Sounds.explosion)
        
        // Check for game over (boss defeated)
        if enemy.type == .boss {
            // Victory condition or next wave
            showWaveAnnouncement("BOSS DEFEATED!")
        }
    }
    
    private func handlePowerUpCollected(_ type: PowerUpType) {
        entityManager.player?.activatePowerUp(type)
        SoundManager.shared.playSound(SoundManager.Sounds.powerUp)
    }
    
    private func checkWaveCompletion() {
        guard let waveInfo = currentWaveInfo else { return }
        
        if gameState.enemiesRemaining <= 0 && !gameState.isBossActive {
            // Wave complete, start next after delay
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) { [weak self] in
                self?.startNextWave()
            }
            currentWaveInfo = nil
        }
    }
    
    // MARK: - UI Updates
    private func updateUI() {
        // Score
        scoreLabel.text = "Score: \(gameState.score)"
        
        // Health bar
        guard let player = entityManager.player else { return }
        
        let healthPercent = CGFloat(player.health) / CGFloat(GameConfig.playerMaxHealth)
        let barWidth = healthFill.parent?.frame.width ?? 146
        
        healthFill.frame = CGRect(
            x: healthFill.frame.origin.x,
            y: healthFill.frame.origin.y,
            width: barWidth * healthPercent,
            height: healthFill.frame.height
        )
        
        // Color based on health
        if healthPercent > 0.6 {
            healthFill.fillColor = .green
        } else if healthPercent > 0.3 {
            healthFill.fillColor = .yellow
        } else {
            healthFill.fillColor = .red
        }
    }
    
    // MARK: - Input Events
    override func keyDown(with event: NSEvent) {
        inputManager.handleKeyDown(with: event)
    }
    
    override func keyUp(with event: NSEvent) {
        inputManager.handleKeyUp(with: event)
    }
    
    override func mouseDown(with event: NSEvent) {
        let location = event.location(in: self)
        inputManager.handleMouseDown(at: location)
    }
    
    override func mouseUp(with event: NSEvent) {
        inputManager.handleMouseUp()
    }
    
    override func mouseDragged(with event: NSEvent) {
        let location = event.location(in: self)
        inputManager.handleMouseMove(to: location)
    }
    
    // MARK: - Cleanup
    deinit {
        entityManager.cleanup()
    }
}

// MARK: - SKPhysicsContactDelegate
extension GameScene: SKPhysicsContactDelegate {
    func didBegin(_ contact: SKPhysicsContact) {
        let collision = contact.bodyA.categoryBitMask | contact.bodyB.categoryBitMask
        
        // Player bullet hits enemy
        if collision == GameConfig.PhysicsCategory.playerBullet | GameConfig.PhysicsCategory.enemy {
            let bulletNode = contact.bodyA.categoryBitMask == GameConfig.PhysicsCategory.playerBullet ?
                contact.bodyA.node as? BulletNode : contact.bodyB.node as? BulletNode
            let enemyNode = contact.bodyA.categoryBitMask == GameConfig.PhysicsCategory.enemy ?
                contact.bodyA.node as? EnemyNode : contact.bodyB.node as? EnemyNode
            
            bulletNode?.destroy()
            enemyNode?.takeDamage(bulletNode?.damage ?? 10)
            
            if enemyNode?.health ?? 0 <= 0 {
                entityManager.removeEnemy(enemyNode!)
            }
        }
        
        // Enemy bullet hits player
        if collision == GameConfig.PhysicsCategory.enemyBullet | GameConfig.PhysicsCategory.player {
            let bulletNode = contact.bodyA.categoryBitMask == GameConfig.PhysicsCategory.enemyBullet ?
                contact.bodyA.node as? BulletNode : contact.bodyB.node as? BulletNode
            bulletNode?.destroy()
            
            entityManager.player?.takeDamage(bulletNode?.damage ?? 15)
            
            if entityManager.player?.health ?? 0 <= 0 {
                gameOver()
            }
        }
        
        // Player collects power-up
        if collision == GameConfig.PhysicsCategory.player | GameConfig.PhysicsCategory.powerUp {
            let powerUpNode = contact.bodyA.categoryBitMask == GameConfig.PhysicsCategory.powerUp ?
                contact.bodyA.node as? PowerUpNode : contact.bodyB.node as? PowerUpNode
            entityManager.collectPowerUp(powerUpNode!)
        }
        
        // Player collides with enemy
        if collision == GameConfig.PhysicsCategory.player | GameConfig.PhysicsCategory.enemy {
            let enemyNode = contact.bodyA.categoryBitMask == GameConfig.PhysicsCategory.enemy ?
                contact.bodyA.node as? EnemyNode : contact.bodyB.node as? EnemyNode
            
            entityManager.player?.takeDamage(20)
            entityManager.removeEnemy(enemyNode!)
            
            if entityManager.player?.health ?? 0 <= 0 {
                gameOver()
            }
        }
    }
    
    private func gameOver() {
        gameState.endGame()
        
        // Show game over UI
        let gameOverLabel = SKLabelNode(text: "GAME OVER")
        gameOverLabel.fontName = "Courier-Bold"
        gameOverLabel.fontSize = 64
        gameOverLabel.fontColor = .red
        gameOverLabel.position = CGPoint(x: 0, y: 0)
        addChild(gameOverLabel)
        
        let finalScore = SKLabelNode(text: "Final Score: \(gameState.score)")
        finalScore.fontName = "Courier-Bold"
        finalScore.fontSize = 32
        finalScore.fontColor = .white
        finalScore.position = CGPoint(x: 0, y: -50)
        addChild(finalScore)
        
        SoundManager.shared.playSound(SoundManager.Sounds.gameOver)
        
        // Cleanup
        entityManager.cleanup()
    }
}
