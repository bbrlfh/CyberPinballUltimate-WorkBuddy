import Foundation
import CoreGraphics
import SpriteKit

// MARK: - 弹珠

final class BallNode: SKShapeNode {
    let id = UUID()
    var isCaptured = false
    var lastFlipperKick: TimeInterval = 0
    var sensorTimes: [String: TimeInterval] = [:]

    init(skin: BallSkin) {
        super.init()
        let radius = Tuning.ballRadius
        path = CGPath(ellipseIn: CGRect(x: -radius, y: -radius, width: radius * 2, height: radius * 2), transform: nil)
        fillColor = UIColor(hex: skin.primaryHex)
        strokeColor = .white
        lineWidth = 1.4
        glowWidth = 7
        zPosition = 20

        let glow = SKSpriteNode(texture: SpriteFactory.glowTexture(diameter: 64, color: UIColor(hex: skin.primaryHex)))
        glow.size = CGSize(width: 62, height: 62)
        glow.blendMode = .add
        glow.alpha = 0.55
        glow.zPosition = -1
        addChild(glow)

        let trail = SKEmitterNode()
        let settings = skin.trail
        trail.particleTexture = SpriteFactory.glowTexture(diameter: settings.pixel ? 12 : 26,
                                                          color: UIColor(hex: skin.primaryHex))
        trail.particleBirthRate = settings.birthRate
        trail.particleLifetime = settings.lifetime
        trail.particleLifetimeRange = 0.08
        trail.particleSpeed = settings.speed
        trail.particleSpeedRange = settings.speed * 0.4
        trail.particleScale = settings.pixel ? 0.55 : 0.75
        trail.particleScaleSpeed = -0.7
        trail.particleAlpha = 0.7
        trail.particleAlphaSpeed = -1.1
        trail.particleColor = UIColor(hex: skin.secondaryHex)
        trail.particleColorBlendFactor = 0.55
        trail.emissionAngleRange = .pi * 2
        trail.particlePositionRange = CGVector(dx: 4, dy: 4)
        trail.zPosition = -2
        addChild(trail)

        let body = SKPhysicsBody(circleOfRadius: radius)
        body.isDynamic = true
        body.affectedByGravity = true
        body.mass = Tuning.ballMass
        body.friction = 0
        body.restitution = 0.48
        body.linearDamping = 0.015
        body.angularDamping = 0.2
        body.usesPreciseCollisionDetection = true
        body.categoryBitMask = PhysicsCategory.ball
        body.collisionBitMask = PhysicsCategory.wall | PhysicsCategory.flipper | PhysicsCategory.bumper | PhysicsCategory.target
        body.contactTestBitMask = PhysicsCategory.wall | PhysicsCategory.flipper | PhysicsCategory.bumper |
                                  PhysicsCategory.target | PhysicsCategory.sensor | PhysicsCategory.boss
        physicsBody = body
    }

    required init?(coder aDecoder: NSCoder) { fatalError("init(coder:) not used") }
}

// MARK: - 挡板

final class FlipperNode: SKShapeNode {
    let isLeft: Bool
    private(set) var isPressed = false
    private let restAngle: CGFloat
    private let activeAngle: CGFloat

    init(isLeft: Bool, position: CGPoint) {
        self.isLeft = isLeft
        let path = CGMutablePath()
        path.move(to: CGPoint(x: 0, y: -12))
        path.addLine(to: CGPoint(x: 70, y: -10))
        path.addLine(to: CGPoint(x: 98, y: -2))
        path.addLine(to: CGPoint(x: 98, y: 3))
        path.addLine(to: CGPoint(x: 70, y: 11))
        path.addLine(to: CGPoint(x: 0, y: 12))
        path.closeSubpath()

        restAngle = isLeft ? -0.42 : CGFloat.pi + 0.42
        activeAngle = isLeft ? 0.42 : CGFloat.pi - 0.42

        super.init()
        self.path = path
        self.position = position
        self.zRotation = restAngle
        fillColor = UIColor(hex: isLeft ? "#1D8BFF" : "#FF2BB8").withAlphaComponent(0.95)
        strokeColor = isLeft ? NeonPalette.cyan : NeonPalette.magenta
        lineWidth = 2.5
        glowWidth = 9

        let strip = SpriteFactory.neonLine(from: CGPoint(x: 8, y: 0), to: CGPoint(x: 86, y: 0),
                                           color: .white, width: 2, glow: 5)
        strip.alpha = 0.7
        addChild(strip)

        let body = SKPhysicsBody(polygonFrom: path)
        body.isDynamic = true
        body.affectedByGravity = false
        body.mass = 9
        body.friction = 0
        body.restitution = 0.35
        body.linearDamping = 0
        body.categoryBitMask = PhysicsCategory.flipper
        body.collisionBitMask = PhysicsCategory.ball
        body.contactTestBitMask = PhysicsCategory.ball
        physicsBody = body
    }

    required init?(coder aDecoder: NSCoder) { fatalError("init(coder:) not used") }

    func setPressed(_ value: Bool) { isPressed = value }

    func update(_ dt: TimeInterval) {
        let target = isPressed ? activeAngle : restAngle
        let step = (isPressed ? 30 : 17) * CGFloat(dt)
        let delta = target - zRotation
        zRotation += max(-step, min(step, delta))
    }

    func tipPoint() -> CGPoint {
        CGPoint(x: position.x + cos(zRotation) * 94,
                y: position.y + sin(zRotation) * 94)
    }
}

// MARK: - 核心反应堆

final class BumperNode: SKShapeNode {
    let id = UUID()
    let color: UIColor

    init(position: CGPoint, color: UIColor) {
        self.color = color
        super.init()
        self.position = position
        path = CGPath(ellipseIn: CGRect(x: -27, y: -27, width: 54, height: 54), transform: nil)
        fillColor = color.withAlphaComponent(0.20)
        strokeColor = color
        lineWidth = 3
        glowWidth = 12

        let inner = SKShapeNode(circleOfRadius: 15)
        inner.fillColor = color.withAlphaComponent(0.42)
        inner.strokeColor = .white
        inner.lineWidth = 1.5
        addChild(inner)

        let halo = SKSpriteNode(texture: SpriteFactory.glowTexture(diameter: 96, color: color))
        halo.size = CGSize(width: 96, height: 96)
        halo.blendMode = .add
        halo.alpha = 0.35
        halo.zPosition = -1
        addChild(halo)

        let body = SKPhysicsBody(circleOfRadius: 29)
        body.isDynamic = false
        body.categoryBitMask = PhysicsCategory.bumper
        body.collisionBitMask = PhysicsCategory.ball
        body.contactTestBitMask = PhysicsCategory.ball
        body.restitution = 0.95
        body.friction = 0
        physicsBody = body
    }

    required init?(coder aDecoder: NSCoder) { fatalError("init(coder:) not used") }

    func hit() {
        removeAction(forKey: "pulse")
        run(.sequence([
            .scale(to: 1.35, duration: 0.06),
            .scale(to: 1.0, duration: 0.16)
        ]), withKey: "pulse")
    }
}

// MARK: - 骇客靶板

final class DropTargetNode: SKShapeNode {
    let id = UUID()
    private(set) var isDown = false
    private let baseY: CGFloat

    init(position: CGPoint) {
        baseY = position.y
        super.init()
        self.position = position
        let rect = CGRect(x: -19, y: -25, width: 38, height: 50)
        path = CGPath(rect: rect, transform: nil)
        fillColor = NeonPalette.amber.withAlphaComponent(0.28)
        strokeColor = NeonPalette.amber
        lineWidth = 2.5
        glowWidth = 8

        for i in -1...1 {
            let bar = SpriteFactory.neonLine(from: CGPoint(x: -12, y: CGFloat(i) * 12),
                                             to: CGPoint(x: 12, y: CGFloat(i) * 12),
                                             color: .white, width: 1.4, glow: 2)
            bar.alpha = 0.8
            addChild(bar)
        }

        let body = SKPhysicsBody(rectangleOf: rect.size)
        body.isDynamic = false
        body.categoryBitMask = PhysicsCategory.target
        body.collisionBitMask = PhysicsCategory.ball
        body.contactTestBitMask = PhysicsCategory.ball
        body.restitution = 0.7
        physicsBody = body
    }

    required init?(coder aDecoder: NSCoder) { fatalError("init(coder:) not used") }

    func knockDown() {
        guard !isDown else { return }
        isDown = true
        physicsBody?.categoryBitMask = 0
        physicsBody?.collisionBitMask = 0
        physicsBody?.contactTestBitMask = 0
        run(.group([
            .move(to: CGPoint(x: position.x, y: baseY - 34), duration: 0.16),
            .fadeAlpha(to:0.18, duration: 0.16)
        ]))
    }

    func resetTarget() {
        isDown = false
        physicsBody?.categoryBitMask = PhysicsCategory.target
        physicsBody?.collisionBitMask = PhysicsCategory.ball
        physicsBody?.contactTestBitMask = PhysicsCategory.ball
        run(.group([
            .move(to: CGPoint(x: position.x, y: baseY), duration: 0.20),
            .fadeAlpha(to:1, duration: 0.20)
        ]))
    }
}

// MARK: - 霓虹风车

final class SpinnerNode: SKNode {
    let sensor: SKShapeNode
    private let blade = SKShapeNode()

    init(position: CGPoint) {
        sensor = SKShapeNode(rectOf: CGSize(width: 22, height: 155), cornerRadius: 6)
        sensor.position = position
        sensor.zRotation = -0.52
        sensor.fillColor = NeonPalette.violet.withAlphaComponent(0.10)
        sensor.strokeColor = NeonPalette.violet.withAlphaComponent(0.55)
        sensor.lineWidth = 1.5
        sensor.userData = ["kind": "spinner", "id": "spinner_main"]

        let sensorBody = SKPhysicsBody(rectangleOf: CGSize(width: 22, height: 155))
        sensorBody.isDynamic = false
        sensorBody.categoryBitMask = PhysicsCategory.sensor
        sensorBody.collisionBitMask = 0
        sensorBody.contactTestBitMask = PhysicsCategory.ball
        sensor.physicsBody = sensorBody

        super.init()
        addChild(sensor)

        self.position = position
        let bladePath = CGMutablePath()
        bladePath.move(to: CGPoint(x: -64, y: -8))
        bladePath.addLine(to: CGPoint(x: 0, y: -5))
        bladePath.addLine(to: CGPoint(x: 64, y: 8))
        bladePath.addLine(to: CGPoint(x: 0, y: 5))
        bladePath.closeSubpath()
        blade.path = bladePath
        blade.fillColor = NeonPalette.cyan.withAlphaComponent(0.7)
        blade.strokeColor = .white
        blade.lineWidth = 1.2
        blade.glowWidth = 6
        blade.zPosition = 2
        addChild(blade)

        let hub = SKShapeNode(circleOfRadius: 8)
        hub.fillColor = NeonPalette.magenta
        hub.strokeColor = .white
        hub.lineWidth = 1
        hub.zPosition = 3
        addChild(hub)
    }

    required init?(coder aDecoder: NSCoder) { fatalError("init(coder:) not used") }

    func spin(times: Int) {
        let angle = CGFloat(times) * .pi * 2
        blade.removeAction(forKey: "spin")
        blade.run(.rotate(byAngle: angle, duration: max(0.12, min(0.85, Double(times) * 0.11))), withKey: "spin")
    }
}

// MARK: - 量子虫洞

final class PortalNode: SKNode {
    let entrySensor: SKShapeNode
    let exitNode: SKShapeNode
    private var rings: [SKShapeNode] = []

    override init() {
        entrySensor = SKShapeNode(circleOfRadius: 40)
        entrySensor.position = TableLayout.portalEntry
        entrySensor.fillColor = NeonPalette.violet.withAlphaComponent(0.12)
        entrySensor.strokeColor = NeonPalette.violet
        entrySensor.lineWidth = 2
        entrySensor.glowWidth = 10
        entrySensor.userData = ["kind": "portalEntry", "id": "portal_entry"]
        let entryBody = SKPhysicsBody(circleOfRadius: 40)
        entryBody.isDynamic = false
        entryBody.categoryBitMask = PhysicsCategory.sensor
        entryBody.collisionBitMask = 0
        entryBody.contactTestBitMask = PhysicsCategory.ball
        entrySensor.physicsBody = entryBody

        exitNode = SKShapeNode(circleOfRadius: 36)
        exitNode.position = TableLayout.portalExit
        exitNode.fillColor = NeonPalette.cyan.withAlphaComponent(0.10)
        exitNode.strokeColor = NeonPalette.cyan
        exitNode.lineWidth = 2.5
        exitNode.glowWidth = 12

        super.init()
        addChild(entrySensor)
        addChild(exitNode)

        for i in 0..<4 {
            let ring = SKShapeNode(circleOfRadius: CGFloat(14 + i * 8))
            ring.strokeColor = (i % 2 == 0 ? NeonPalette.magenta : NeonPalette.cyan).withAlphaComponent(0.75)
            ring.lineWidth = 2
            ring.glowWidth = 5
            ring.blendMode = .add
            ring.run(.repeatForever(.rotate(byAngle: (i % 2 == 0 ? 1 : -1) * .pi * 2,
                                            duration: 2.2 + Double(i) * 0.8)))
            entrySensor.addChild(ring)
            rings.append(ring)
        }

        let exitGlow = SKSpriteNode(texture: SpriteFactory.glowTexture(diameter: 120, color: NeonPalette.cyan))
        exitGlow.size = CGSize(width: 130, height: 130)
        exitGlow.blendMode = .add
        exitGlow.alpha = 0.35
        exitNode.addChild(exitGlow)
    }

    required init?(coder aDecoder: NSCoder) { fatalError("init(coder:) not used") }

    func setCaptured(_ value: Bool) {
        for ring in rings { ring.alpha = value ? 0.35 : 1 }
        exitNode.alpha = value ? 0.4 : 1
    }
}

// MARK: - 激光反推器

final class KickbackNode: SKNode {
    let sensor: SKShapeNode
    private let beam: SKShapeNode
    private var chargeGlow: SKSpriteNode

    private(set) var isCharged = false

    override init() {
        sensor = SKShapeNode(rectOf: CGSize(width: 52, height: 92), cornerRadius: 6)
        sensor.position = CGPoint(x: -308, y: -556)
        sensor.fillColor = NeonPalette.lime.withAlphaComponent(0.06)
        sensor.strokeColor = NeonPalette.lime.withAlphaComponent(0.45)
        sensor.lineWidth = 1.5
        sensor.userData = ["kind": "kickback", "id": "kickback_left"]

        let body = SKPhysicsBody(rectangleOf: CGSize(width: 52, height: 92))
        body.isDynamic = false
        body.categoryBitMask = PhysicsCategory.sensor
        body.collisionBitMask = 0
        body.contactTestBitMask = PhysicsCategory.ball
        sensor.physicsBody = body

        beam = SpriteFactory.neonLine(from: CGPoint(x: 0, y: -46), to: CGPoint(x: 0, y: 46),
                                      color: NeonPalette.lime, width: 4, glow: 10)
        sensor.addChild(beam)

        chargeGlow = SKSpriteNode(texture: SpriteFactory.glowTexture(diameter: 96, color: NeonPalette.lime))
        chargeGlow.size = CGSize(width: 96, height: 110)
        chargeGlow.blendMode = .add
        chargeGlow.alpha = 0
        sensor.addChild(chargeGlow)

        super.init()
        addChild(sensor)
    }

    required init?(coder aDecoder: NSCoder) { fatalError("init(coder:) not used") }

    func charge() {
        guard !isCharged else { return }
        isCharged = true
        chargeGlow.alpha = 0.55
        beam.alpha = 1
    }

    @discardableResult
    func consume() -> Bool {
        guard isCharged else { return false }
        isCharged = false
        chargeGlow.alpha = 0
        beam.alpha = 0.25
        return true
    }
}

// MARK: - 全息 AI Boss

final class BossNode: SKNode {
    let core: SKShapeNode
    private let hpFill = SKShapeNode(rect: CGRect(x: 0, y: 0, width: 240, height: 9))
    private let shieldFill = SKShapeNode(rect: CGRect(x: 0, y: 0, width: 240, height: 7))

    override init() {
        core = SKShapeNode(circleOfRadius: 58)
        core.position = TableLayout.bossCenter
        core.fillColor = NeonPalette.violet.withAlphaComponent(0.22)
        core.strokeColor = NeonPalette.magenta
        core.lineWidth = 3
        core.glowWidth = 14
        core.userData = ["kind": "boss", "id": "boss_core"]

        let body = SKPhysicsBody(circleOfRadius: 58)
        body.isDynamic = false
        body.categoryBitMask = PhysicsCategory.boss
        body.collisionBitMask = 0
        body.contactTestBitMask = PhysicsCategory.ball
        core.physicsBody = body

        super.init()
        addChild(core)

        for radius in [CGFloat(70), CGFloat(82)] {
            let ring = SKShapeNode(circleOfRadius: radius)
            ring.strokeColor = NeonPalette.cyan.withAlphaComponent(0.35)
            ring.lineWidth = 1.5
            ring.blendMode = .add
            ring.position = TableLayout.bossCenter
            ring.run(.repeatForever(.rotate(byAngle: radius > 75 ? -.pi * 2 : .pi * 2, duration: 6)))
            addChild(ring)
            let dash = SKShapeNode(path: CGPath(ellipseIn: CGRect(x: -radius, y: -3, width: 6, height: 6), transform: nil))
            dash.fillColor = NeonPalette.cyan
            dash.strokeColor = .clear
            ring.addChild(dash)
        }

        let eye = SKSpriteNode(texture: SpriteFactory.glowTexture(diameter: 96, color: NeonPalette.magenta))
        eye.size = CGSize(width: 100, height: 100)
        eye.blendMode = .add
        eye.alpha = 0.55
        core.addChild(eye)

        let face = SpriteFactory.label("AI", size: 26, color: .white)
        core.addChild(face)

        let hpBack = SKShapeNode(rect: CGRect(x: 0, y: 0, width: 240, height: 9))
        hpBack.position = CGPoint(x: -120, y: 568)
        hpBack.fillColor = UIColor.white.withAlphaComponent(0.08)
        hpBack.strokeColor = .clear
        addChild(hpBack)

        hpFill.position = hpBack.position
        hpFill.fillColor = NeonPalette.red
        hpFill.strokeColor = .clear
        addChild(hpFill)

        let shieldBack = SKShapeNode(rect: CGRect(x: 0, y: 0, width: 240, height: 7))
        shieldBack.position = CGPoint(x: -120, y: 584)
        shieldBack.fillColor = UIColor.white.withAlphaComponent(0.06)
        shieldBack.strokeColor = .clear
        addChild(shieldBack)

        shieldFill.position = shieldBack.position
        shieldFill.fillColor = NeonPalette.cyan
        shieldFill.strokeColor = .clear
        addChild(shieldFill)
    }

    required init?(coder aDecoder: NSCoder) { fatalError("init(coder:) not used") }

    func update(hp: Int, maxHP: Int, shield: Int, maxShield: Int) {
        let hpRatio = max(0, min(1, CGFloat(hp) / CGFloat(max(1, maxHP))))
        let shieldRatio = max(0, min(1, CGFloat(shield) / CGFloat(max(1, maxShield))))
        hpFill.xScale = hpRatio
        shieldFill.xScale = shieldRatio
        core.alpha = 0.35 + hpRatio * 0.65
    }

    func hitFlash() {
        core.run(.sequence([
            .colorize(with: .white, colorBlendFactor: 0.8, duration: 0.05),
            .colorize(withColorBlendFactor: 0, duration: 0.18)
        ]))
    }

    func empFlash() {
        let flicker = SKAction.sequence([
            .fadeAlpha(to:0.15, duration: 0.06),
            .fadeAlpha(to:1, duration: 0.06),
            .fadeAlpha(to:0.25, duration: 0.06),
            .fadeAlpha(to:1, duration: 0.06)
        ])
        core.run(.repeat(flicker, count: 3))
    }

    func defeatFlash() {
        core.run(.sequence([.scale(to: 1.6, duration: 0.25), .fadeAlpha(to:0, duration: 0.4)]))
    }
}

// MARK: - 粒子与冲击波

enum ParticleFX {
    static func burst(at point: CGPoint, color: UIColor, count: Int = 14, speed: CGFloat = 150) -> SKEmitterNode {
        let emitter = SKEmitterNode()
        emitter.particleTexture = SpriteFactory.glowTexture(diameter: 18, color: color)
        emitter.position = point
        emitter.particleBirthRate = CGFloat(count) * 12
        emitter.particleLifetime = 0.45
        emitter.particleLifetimeRange = 0.2
        emitter.particleSpeed = speed
        emitter.particleSpeedRange = speed * 0.8
        emitter.particleScale = 0.65
        emitter.particleScaleSpeed = -1.0
        emitter.particleAlpha = 0.95
        emitter.particleAlphaSpeed = -1.6
        emitter.emissionAngleRange = .pi * 2
        emitter.particleColor = color
        emitter.particleColorBlendFactor = 0.8
        emitter.particleBlendMode = .add
        emitter.zPosition = 40
        emitter.run(.sequence([
            .wait(forDuration:0.07),
            .run { [weak emitter] in emitter?.particleBirthRate = 0 },
            .wait(forDuration:0.8),
            .removeFromParent()
        ]))
        return emitter
    }

    static func shockwave(at point: CGPoint, color: UIColor, radius: CGFloat = 12) -> SKShapeNode {
        let ring = SKShapeNode(circleOfRadius: radius)
        ring.position = point
        ring.strokeColor = color
        ring.lineWidth = 3
        ring.glowWidth = 8
        ring.blendMode = .add
        ring.zPosition = 15
        ring.run(.group([
            .scale(to: 3.2, duration: 0.36),
            .fadeAlpha(to:0, duration: 0.36),
            .sequence([.wait(forDuration:0.38), .removeFromParent()])
        ]))
        return ring
    }
}
