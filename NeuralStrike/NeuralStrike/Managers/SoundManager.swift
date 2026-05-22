//
//  SoundManager.swift
//  NeuralStrike
//
//  Manages sound effects and background music
//

import Foundation
import SpriteKit
import AVFoundation

class SoundManager {
    // MARK: - Singleton
    static let shared = SoundManager()
    
    // MARK: - Properties
    private var audioPlayer: AVAudioPlayer?
    private var soundEffects: [String: AVAudioPlayer] = [:]
    private var isMuted: Bool = false
    private var masterVolume: Float = 0.7
    
    // Sound effect names
    struct Sounds {
        static let playerShoot = "player_shoot"
        static let enemyShoot = "enemy_shoot"
        static let explosion = "explosion"
        static let powerUp = "powerup"
        static let hit = "hit"
        static let bossAppear = "boss_appear"
        static let waveStart = "wave_start"
        static let gameOver = "game_over"
    }
    
    // MARK: - Initialization
    private init() {
        setupAudioSession()
    }
    
    // MARK: - Setup
    private func setupAudioSession() {
        #if os(iOS)
        do {
            try AVAudioSession.sharedInstance().setCategory(.ambient, mode: .default)
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            print("Failed to set up audio session: \(error)")
        }
        #endif
    }
    
    // MARK: - Background Music
    func playBackgroundMusic(filename: String, loop: Bool = true) {
        guard !isMuted else { return }
        
        stopBackgroundMusic()
        
        guard let url = Bundle.main.url(forResource: filename, withExtension: "mp3") ??
                        Bundle.main.url(forResource: filename, withExtension: "wav") else {
            print("Background music file not found: \(filename)")
            return
        }
        
        do {
            audioPlayer = try AVAudioPlayer(contentsOf: url)
            audioPlayer?.volume = masterVolume * 0.5
            audioPlayer?.numberOfLoops = loop ? -1 : 0
            audioPlayer?.prepareToPlay()
            audioPlayer?.play()
        } catch {
            print("Error playing background music: \(error)")
        }
    }
    
    func stopBackgroundMusic() {
        audioPlayer?.stop()
        audioPlayer = nil
    }
    
    func pauseBackgroundMusic() {
        audioPlayer?.pause()
    }
    
    func resumeBackgroundMusic() {
        audioPlayer?.play()
    }
    
    // MARK: - Sound Effects
    func playSound(_ soundName: String) {
        guard !isMuted else { return }
        
        // Load sound if not cached
        if soundEffects[soundName] == nil {
            loadSoundEffect(soundName)
        }
        
        // Play the sound
        if let player = soundEffects[soundName] {
            player.currentTime = 0
            player.volume = masterVolume
            player.play()
        }
    }
    
    private func loadSoundEffect(_ name: String) {
        guard let url = Bundle.main.url(forResource: name, withExtension: "wav") ??
                        Bundle.main.url(forResource: name, withExtension: "mp3") else {
            print("Sound effect not found: \(name)")
            return
        }
        
        do {
            let player = try AVAudioPlayer(contentsOf: url)
            player.prepareToPlay()
            soundEffects[name] = player
        } catch {
            print("Error loading sound effect: \(error)")
        }
    }
    
    // MARK: - Volume Control
    func setMasterVolume(_ volume: Float) {
        masterVolume = max(0, min(1, volume))
    }
    
    func toggleMute() {
        isMuted.toggle()
        if isMuted {
            audioPlayer?.volume = 0
        } else {
            audioPlayer?.volume = masterVolume * 0.5
        }
    }
    
    // MARK: - Preload Common Sounds
    func preloadSounds() {
        let commonSounds = [
            Sounds.playerShoot,
            Sounds.enemyShoot,
            Sounds.explosion,
            Sounds.powerUp,
            Sounds.hit,
            Sounds.bossAppear,
            Sounds.waveStart,
            Sounds.gameOver
        ]
        
        for sound in commonSounds {
            loadSoundEffect(sound)
        }
    }
}
