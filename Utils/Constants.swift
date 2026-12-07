import Foundation
import CoreGraphics
import SpriteKit

// MARK: - 物理分类
// 用位掩码把「谁和谁碰撞」「谁只做触发」分开，避免传感器把球弹飞。
enum PhysicsCategory {
    static let ball: UInt32    = 1 << 0
    static let wall: UInt32    = 1 << 1
    static let flipper: UInt32 = 1 << 2
    static let bumper: UInt32  = 1 << 3
    static let target: UInt32  = 1 << 4
    static let sensor: UInt32  = 1 << 5
    static let boss: UInt32    = 1 << 6
}

// MARK: - 台面坐标
// 逻辑分辨率固定 720×1280，scaleMode = .aspectFit，所有机关坐标以此为准。
enum TableLayout {
    static let size = CGSize(width: 720, height: 1280)
    static let halfWidth: CGFloat = 360
    static let halfHeight: CGFloat = 640
    static let wallX: CGFloat = 338
    static let topY: CGFloat = 610
    static let drainY: CGFloat = -682

    static let leftFlipper = CGPoint(x: -118, y: -512)
    static let rightFlipper = CGPoint(x: 118, y: -512)
    static let launchSpawn = CGPoint(x: 294, y: -556)

    static let portalEntry = CGPoint(x: -196, y: 44)
    static let portalExit = CGPoint(x: 222, y: 458)
    static let bossCenter = CGPoint(x: 0, y: 482)

    static let bumpers = [
        CGPoint(x: -78, y: 214),
        CGPoint(x: 78, y: 238),
        CGPoint(x: 0, y: 322)
    ]

    static let dropTargets = [
        CGPoint(x: -278, y: 118),
        CGPoint(x: -278, y: 190),
        CGPoint(x: -278, y: 262)
    ]

    static let multiplierLanes = [
        CGPoint(x: -66, y: 562),
        CGPoint(x: 0, y: 562),
        CGPoint(x: 66, y: 562)
    ]
}

// MARK: - 霓虹色板
enum NeonPalette {
    static let cyan    = SKColor(red: 0.10, green: 0.94, blue: 1.00, alpha: 1)
    static let magenta = SKColor(red: 1.00, green: 0.16, blue: 0.72, alpha: 1)
    static let lime    = SKColor(red: 0.42, green: 1.00, blue: 0.36, alpha: 1)
    static let amber   = SKColor(red: 1.00, green: 0.74, blue: 0.18, alpha: 1)
    static let violet  = SKColor(red: 0.58, green: 0.30, blue: 1.00, alpha: 1)
    static let red     = SKColor(red: 1.00, green: 0.24, blue: 0.30, alpha: 1)
    static let ice     = SKColor(red: 0.82, green: 0.96, blue: 1.00, alpha: 1)
    static let deep    = SKColor(red: 0.015, green: 0.018, blue: 0.055, alpha: 1)
}

// MARK: - 数值基线
// SpriteKit 内部 1 米 ≈ 150 点，gravity -6.8 ≈ -1020 pt/s²。
// 冲量 = 质量 × 速度(m/s)，所以质量 0.19 的球用 3.1 冲量约得 16.3 m/s，
// 足以从底部打到 1100 点高（需约 14 m/s），留约 15% 余量给摩擦损耗。
enum Tuning {
    static let gravity: CGFloat = -6.8
    static let ballRadius: CGFloat = 13
    static let ballMass: CGFloat = 0.19

    static let launchImpulseMin: CGFloat = 1.85
    static let launchImpulseMax: CGFloat = 3.15
    static let chargeSeconds: TimeInterval = 1.15

    static let flipperImpulse: CGFloat = 2.35
    static let nudgeImpulse: CGFloat = 0.30
    static let bumperImpulse: CGFloat = 1.05
    static let kickbackImpulse: CGFloat = 3.45
    static let portalExitImpulse: CGFloat = 2.70
    static let orbitImpulse: CGFloat = 0.55

    static let timeAttackSeconds = 120
    static let timeAttackDrainPenalty = 5
    static let empInterval: TimeInterval = 25
    static let portalCapture: TimeInterval = 0.6
    static let overdriveDuration: TimeInterval = 18
    static let baseShieldDuration: TimeInterval = 10
    static let maxMultiplier = 5
    static let tiltLimit = 3
    static let sensorCooldown: TimeInterval = 0.45
    static let bossBaseHP = 1000
    static let bossBaseShield = 100
}
