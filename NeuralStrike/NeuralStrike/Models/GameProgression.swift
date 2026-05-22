//
//  GameState.swift
//  NeuralStrike
//
//  Game state management and progression
//

import Foundation

enum GameState {
    case menu
    case playing
    case paused
    case gameOver
    case victory
}

struct WaveInfo {
    let waveNumber: Int
    let enemyCount: Int
    let hasBoss: Bool
    let difficultyMultiplier: CGFloat
}

class GameProgression {
    // MARK: - Properties
    var currentState: GameState = .menu
    var score: Int = 0
    var highScore: Int = 0
    var currentWave: Int = 0
    var enemiesRemaining: Int = 0
    var isBossActive: Bool = false
    
    // Difficulty scaling
    private var difficultyMultiplier: CGFloat = 1.0
    
    // MARK: - Initialization
    init() {
        loadHighScore()
    }
    
    // MARK: - Wave Management
    func startNextWave() -> WaveInfo {
        currentWave += 1
        updateDifficulty()
        
        let hasBoss = currentWave % GameConfig.bossWaveInterval == 0
        let enemyCount = hasBoss ? 
            GameConfig.enemiesPerWave : 
            GameConfig.enemiesPerWave + (currentWave / 2)
        
        enemiesRemaining = enemyCount
        isBossActive = hasBoss
        
        return WaveInfo(
            waveNumber: currentWave,
            enemyCount: enemyCount,
            hasBoss: hasBoss,
            difficultyMultiplier: difficultyMultiplier
        )
    }
    
    func enemyDefeated(isBoss: Bool = false) {
        if isBoss {
            score += GameConfig.bossScore
            isBossActive = false
        } else {
            score += Int(Double(GameConfig.enemyBaseScore) * difficultyMultiplier)
        }
        
        enemiesRemaining -= 1
        
        if enemiesRemaining <= 0 && !isBossActive {
            // Wave complete bonus
            score += GameConfig.waveBonus
        }
    }
    
    // MARK: - Difficulty Scaling
    private func updateDifficulty() {
        // Increase difficulty with each wave
        difficultyMultiplier = 1.0 + (CGFloat(currentWave) * 0.1)
    }
    
    func getCurrentDifficulty() -> CGFloat {
        return difficultyMultiplier
    }
    
    // MARK: - High Score
    func loadHighScore() {
        highScore = UserDefaults.standard.integer(forKey: "NeuralStrike_HighScore")
    }
    
    func saveHighScoreIfNeeded() {
        if score > highScore {
            highScore = score
            UserDefaults.standard.set(highScore, forKey: "NeuralStrike_HighScore")
        }
    }
    
    // MARK: - State Transitions
    func startGame() {
        currentState = .playing
        score = 0
        currentWave = 0
        difficultyMultiplier = 1.0
    }
    
    func pauseGame() {
        if currentState == .playing {
            currentState = .paused
        }
    }
    
    func resumeGame() {
        if currentState == .paused {
            currentState = .playing
        }
    }
    
    func endGame() {
        currentState = .gameOver
        saveHighScoreIfNeeded()
    }
}
