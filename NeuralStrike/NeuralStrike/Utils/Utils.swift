//
//  Utils.swift
//  NeuralStrike
//
//  Utility extensions and helper functions
//

import SpriteKit
import CoreGraphics

// MARK: - Color Extensions
extension SKColor {
    /// Create SKColor from hex string (e.g., "#FF0066" or "FF0066")
    convenience init?(hex: String) {
        var hexSanitized = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        hexSanitized = hexSanitized.replacingOccurrences(of: "#", with: "")
        
        var rgb: UInt64 = 0
        guard Scanner(string: hexSanitized).scanHexInt64(&rgb) else {
            return nil
        }
        
        let r = CGFloat((rgb & 0xFF0000) >> 16) / 255.0
        let g = CGFloat((rgb & 0x00FF00) >> 8) / 255.0
        let b = CGFloat(rgb & 0x0000FF) / 255.0
        
        self.init(red: r, green: g, blue: b, alpha: 1.0)
    }
    
    /// Convert SKColor to hex string
    var toHex: String? {
        var r: CGFloat = 0
        var g: CGFloat = 0
        var b: CGFloat = 0
        var a: CGFloat = 0
        
        guard getRed(&r, green: &g, blue: &b, alpha: &a) else {
            return nil
        }
        
        let rgb: Int = (Int(r * 255) << 16) | (Int(g * 255) << 8) | (Int(b * 255) << 0)
        return String(format: "#%06X", rgb)
    }
}

// MARK: - CGPoint Extensions
extension CGPoint {
    /// Distance to another point
    func distance(to point: CGPoint) -> CGFloat {
        let dx = x - point.x
        let dy = y - point.y
        return sqrt(dx * dx + dy * dy)
    }
    
    /// Vector to another point
    func vector(to point: CGPoint) -> CGVector {
        return CGVector(dx: point.x - x, dy: point.y - y)
    }
    
    /// Normalize to unit vector
    func normalized() -> CGPoint {
        let magnitude = sqrt(x * x + y * y)
        guard magnitude > 0 else { return .zero }
        return CGPoint(x: x / magnitude, y: y / magnitude)
    }
    
    /// Scale by factor
    func scaled(by factor: CGFloat) -> CGPoint {
        return CGPoint(x: x * factor, y: y * factor)
    }
    
    /// Linear interpolation between two points
    static func lerp(from: CGPoint, to: CGPoint, t: CGFloat) -> CGPoint {
        return CGPoint(
            x: from.x + (to.x - from.x) * t,
            y: from.y + (to.y - from.y) * t
        )
    }
}

// MARK: - CGVector Extensions
extension CGVector {
    /// Create from angle in radians
    init(angle: CGFloat, magnitude: CGFloat = 1.0) {
        self.init(
            dx: cos(angle) * magnitude,
            dy: sin(angle) * magnitude
        )
    }
    
    /// Get angle in radians
    var angle: CGFloat {
        return atan2(dy, dx)
    }
    
    /// Get magnitude (length)
    var magnitude: CGFloat {
        return sqrt(dx * dx + dy * dy)
    }
    
    /// Normalize to unit vector
    func normalized() -> CGVector {
        let mag = magnitude
        guard mag > 0 else { return .zero }
        return CGVector(dx: dx / mag, dy: dy / mag)
    }
    
    /// Perpendicular vector (rotated 90 degrees)
    var perpendicular: CGVector {
        return CGVector(dx: -dy, dy: dx)
    }
    
    /// Dot product with another vector
    func dot(_ other: CGVector) -> CGFloat {
        return dx * other.dx + dy * other.dy
    }
    
    /// Cross product (returns z-component in 2D)
    func cross(_ other: CGVector) -> CGFloat {
        return dx * other.dy - dy * other.dx
    }
}

// MARK: - CGSize Extensions
extension CGSize {
    /// Area of the size
    var area: CGFloat {
        return width * height
    }
    
    /// Half width
    var halfWidth: CGFloat {
        return width / 2
    }
    
    /// Half height
    var halfHeight: CGFloat {
        return height / 2
    }
    
    /// Center point from origin
    var center: CGPoint {
        return CGPoint(x: halfWidth, y: halfHeight)
    }
}

// MARK: - CGRect Extensions
extension CGRect {
    /// Random point inside the rectangle
    func randomPoint() -> CGPoint {
        return CGPoint(
            x: CGFloat.random(in: minX..<maxX),
            y: CGFloat.random(in: minY..<maxY)
        )
    }
    
    /// Check if point is within bounds (with optional margin)
    func contains(_ point: CGPoint, margin: CGFloat = 0) -> Bool {
        return point.x >= minX + margin &&
               point.x <= maxX - margin &&
               point.y >= minY + margin &&
               point.y <= maxY - margin
    }
}

// MARK: - Array Extensions
extension Array {
    /// Get random element
    func randomElement(default defaultValue: Element) -> Element {
        return randomElement() ?? defaultValue
    }
    
    /// Safe subscript with default
    subscript(safe index: Index, default defaultValue: Element) -> Element {
        return indices.contains(index) ? self[index] : defaultValue
    }
}

// MARK: - Floating Point Extensions
extension Float {
    /// Clamp value between min and max
    func clamped(min minValue: Float, max maxValue: Float) -> Float {
        return Swift.min(Swift.max(self, minValue), maxValue)
    }
    
    /// Linear interpolation
    static func lerp(from: Float, to: Float, t: Float) -> Float {
        return from + (to - from) * t
    }
}

extension Double {
    /// Clamp value between min and max
    func clamped(min minValue: Double, max maxValue: Double) -> Double {
        return Swift.min(Swift.max(self, minValue), maxValue)
    }
    
    /// Linear interpolation
    static func lerp(from: Double, to: Double, t: Double) -> Double {
        return from + (to - from) * t
    }
}

extension CGFloat {
    /// Clamp value between min and max
    func clamped(min minValue: CGFloat, max maxValue: CGFloat) -> CGFloat {
        return Swift.min(Swift.max(self, minValue), maxValue)
    }
    
    /// Linear interpolation
    static func lerp(from: CGFloat, to: CGFloat, t: CGFloat) -> CGFloat {
        return from + (to - from) * t
    }
    
    /// Convert degrees to radians
    static func degreesToRadians(_ degrees: CGFloat) -> CGFloat {
        return degrees * .pi / 180
    }
    
    /// Convert radians to degrees
    static func radiansToDegrees(_ radians: CGFloat) -> CGFloat {
        return radians * 180 / .pi
    }
}

// MARK: - Int Extensions
extension Int {
    /// Random integer in range (inclusive)
    static func random(in range: ClosedRange<Int>) -> Int {
        return Int.random(in: range.lowerBound..<range.upperBound + 1)
    }
}

// MARK: - TimeInterval Extensions
extension TimeInterval {
    /// Format as MM:SS
    func formattedTime() -> String {
        let minutes = Int(self) / 60
        let seconds = Int(self) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
    
    /// Format as seconds with decimals
    func formattedSeconds() -> String {
        return String(format: "%.2fs", self)
    }
}

// MARK: - SKNode Extensions
extension SKNode {
    /// Remove all children
    func removeAllChildren() {
        children.forEach { $0.removeFromParent() }
    }
    
    /// Shake effect
    func shake(duration: TimeInterval = 0.3, amplitude: CGFloat = 5) {
        let shake = SKAction.sequence([
            SKAction.moveBy(x: -amplitude, y: 0, duration: 0.05),
            SKAction.moveBy(x: amplitude * 2, y: 0, duration: 0.1),
            SKAction.moveBy(x: -amplitude, y: 0, duration: 0.05),
            SKAction.moveBy(x: 0, y: -amplitude, duration: 0.05),
            SKAction.moveBy(x: 0, y: amplitude * 2, duration: 0.1),
            SKAction.moveBy(x: 0, y: -amplitude, duration: 0.05)
        ])
        run(shake)
    }
    
    /// Fade out and remove
    func fadeOutAndRemove(duration: TimeInterval = 0.3) {
        let fadeOut = SKAction.fadeAlpha(to: 0, duration: duration)
        let remove = SKAction.removeFromParent()
        run(SKAction.sequence([fadeOut, remove]))
    }
}

// MARK: - Math Helpers
func clamp<T: Comparable>(_ value: T, min minValue: T, max maxValue: T) -> T {
    return Swift.min(Swift.max(value, minValue), maxValue)
}

func lerp<T: FloatingPoint>(from: T, to: T, t: T) -> T {
    return from + (to - from) * t
}

func randomInRange(_ range: ClosedRange<CGFloat>) -> CGFloat {
    return CGFloat.random(in: range)
}
