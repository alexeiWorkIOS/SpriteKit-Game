//
//  InputManager.swift
//  NeuralStrike
//
//  Handles keyboard and mouse/touch input for player control
//

import Foundation
import SpriteKit
import Combine

class InputManager {
    // MARK: - Properties
    var moveLeft: Bool = false
    var moveRight: Bool = false
    var moveUp: Bool = false
    var moveDown: Bool = false
    var isFiring: Bool = false
    
    var targetPosition: CGPoint?
    
    // Keyboard tracking
    private var pressedKeys: Set<CGKeyCode> = []
    
    // Combine publishers for reactive input
    let inputDidChange = PassthroughSubject<Void, Never>()
    
    // MARK: - Key Mappings
    private let keyMappings: [CGKeyCode: String] = [
        0: "A",      // A
        1: "S",      // S
        2: "D",      // D
        3: "F",      // F
        4: "H",      // H (not used)
        5: "G",      // G (not used)
        6: "Z",      // Z (not used)
        7: "X",      // X (not used)
        8: "C",      // C (not used)
        9: "V",      // V (not used)
        12: "Q",     // Q
        13: "W",     // W
        14: "E",     // E
        15: "R",     // R
        16: "Y",     // Y (not used)
        17: "T",     // T
        32: "Space", // Space
        35: "'",     // ' (not used)
        36: "Return",// Return
        37: "Tab",   // Tab
        38: "Space2",// Space (alternate)
        123: "LeftArrow",
        124: "RightArrow",
        125: "DownArrow",
        126: "UpArrow"
    ]
    
    // MARK: - Initialization
    init() {
        setupInputHandlers()
    }
    
    // MARK: - Setup
    private func setupInputHandlers() {
        // Input handlers are set up by the scene
        // This class provides the interface
    }
    
    // MARK: - Keyboard Input
    func handleKeyDown(with event: NSEvent) {
        guard let keyCode = event.keyCode as CGKeyCode? else { return }
        
        pressedKeys.insert(keyCode)
        updateMovementState()
    }
    
    func handleKeyUp(with event: NSEvent) {
        guard let keyCode = event.keyCode as CGKeyCode? else { return }
        
        pressedKeys.remove(keyCode)
        updateMovementState()
        
        // Handle single-press actions
        if keyCode == 32 || keyCode == 38 { // Space
            isFiring = false
        }
    }
    
    private func updateMovementState() {
        moveLeft = false
        moveRight = false
        moveUp = false
        moveDown = false
        
        for keyCode in pressedKeys {
            switch keyCode {
            case 0, 123: // A or Left Arrow
                moveLeft = true
            case 2, 124: // D or Right Arrow
                moveRight = true
            case 13, 126: // W or Up Arrow
                moveUp = true
            case 1, 125: // S or Down Arrow
                moveDown = true
            case 32, 38: // Space
                isFiring = true
            default:
                break
            }
        }
        
        inputDidChange.send(())
    }
    
    // MARK: - Mouse/Touch Input
    func handleMouseDown(at position: CGPoint) {
        isFiring = true
        targetPosition = position
    }
    
    func handleMouseUp() {
        isFiring = false
    }
    
    func handleMouseMove(to position: CGPoint) {
        if isFiring {
            targetPosition = position
        }
    }
    
    // MARK: - Get Movement Vector
    func getMovementVector() -> CGVector {
        var dx: CGFloat = 0
        var dy: CGFloat = 0
        
        if moveLeft { dx -= 1 }
        if moveRight { dx += 1 }
        if moveUp { dy += 1 }
        if moveDown { dy -= 1 }
        
        // Normalize diagonal movement
        if dx != 0 && dy != 0 {
            let magnitude = sqrt(dx * dx + dy * dy)
            dx /= magnitude
            dy /= magnitude
        }
        
        return CGVector(dx: dx, dy: dy)
    }
    
    // MARK: - Reset
    func reset() {
        moveLeft = false
        moveRight = false
        moveUp = false
        moveDown = false
        isFiring = false
        targetPosition = nil
        pressedKeys.removeAll()
    }
}
