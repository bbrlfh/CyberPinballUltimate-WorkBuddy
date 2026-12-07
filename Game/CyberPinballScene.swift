import Foundation
import CoreGraphics
import SpriteKit
import UIKit

/// 台面主场景：物理、三模式规则、机关联动、多球、Boss、EMP、Tilt 全部在这里收口。
/// 规则层只写 GameState，UI 层只读 GameState，避免双向绑定造成重入。
final class CyberPinballScene: SKScene, SKPhysicsContactDelegate {
    weak var state: GameState?
    let mode: GameMode
    let manager: GameManager

    private let audio = SynthSoundManager.shared
    private let motionDetector = MotionNudgeDetector()

    private var background: CyberBackgroundNode!
    private let tableRoot = SKNode()
    private var balls: [BallNode] = []
    private var flippers: [FlipperNode] = []
    private var bumpers: [BumperNode] = []
    private var targets: [DropTargetNode] = []
    private var spinner: SpinnerNode!
    private var portal: PortalNode!
    private var kickback: KickbackNode!
    private var boss: BossNode?
    private var laneSensors: [SKShapeNode] = []
    private var orbitSensors: [SKShapeNode] = []
    private var shieldLine: SKShapeNode!
    private var tiltOverlay: SKShapeNode?

    private var leftTouches: Set<ObjectIdentifier> = []
    private var rightTouches: Set<ObjectIdentifier> = []
    private var chargeTouches: Set<ObjectIdentifier> = []

    private var lastUpdate: TimeInterval = 0
    private var elapsed: TimeInterval = 0
    private var empClock: TimeInterval = 0
    private var shieldRemaining: TimeInterval = 0
    private var isCharging = false
    private var charge: CGFloat = 0
    private var hasLaunched = false
    private var gameEnded = false
    private var shieldBroken = false

    init(mode: GameMode, state: GameState, manager: GameManager) {
        self.mode = mode
        self.state = state
        self.manager = manager
        super.init(size: TableLayout.size)
        // 场景内容全部以 (0,0) 为中心布局，锚点必须锁定中心。
        // 侧载环境下曾因锚点漂移导致台面偏移到左下角被裁切，这里显式钉死。
        self.anchorPoint = CGPoint(x: 0.5, y: 0.5)
        self.scaleMode = .aspectFit
        self.backgroundColor = .black
    }

    required init?(coder aDecoder: NSCoder) { fatalError("init(coder:) not used") }

    override func didMove(to view: SKView) {
        physicsWorld.gravity = CGVector(dx: 0, dy: Tuning.gravity)
        physicsWorld.contactDelegate = self

        background = CyberBackgroundNode(theme: manager.selectedBackground, size: TableLayout.size)
        addChild(background)
        addChild(tableRoot)

        configureModeState()
        buildWalls()
        buildSlingshots()
        buildFlippers()
        buildBumpers()
        buildTargets()
        buildSpinner()
        buildPortal()
        buildKickback()
        buildLanes()
        buildOrbit()
        buildDrainShield()

        if mode == .bossRaid { buildBoss() }

        audio.setEnabled(manager.soundEnabled)
        if manager.nudgeEnabled {
            motionDetector.onNudge = { [weak self] direction in
                self?.nudge(direction)
            }
            motionDetector.start()
        }

        state?.postBanner("HOLD RIGHT · RELEASE TO LAUNCH", color: "#19E7FF", size: 30)
    }

    override func willMove(from view: SKView) {
        motionDetector.stop()
    }

    // MARK: - 模式初始化

    private func configureModeState() {
        guard let state else { return }
        state.score = 0
        state.multiplier = 1
        state.combo = 0
        state.maxCombo = 0
        state.overdriveProgress = 0
        state.isOverdrive = false
        state.nudgeCount = 0
        state.isTilted = false
        state.isGameOver = false
        state.portalUses = 0
        state.litLanes = []
        state.kickbackReady = false
        switch mode {
        case .classic:
            state.ballsRemaining = 3
        case .timeAttack:
            state.ballsRemaining = 0
            state.timeRemaining = Tuning.timeAttackSeconds
        case .bossRaid:
            state.ballsRemaining = 3
            state.bossPhase = 1
            state.bossMaxHP = Tuning.bossBaseHP
            state.bossHP = Tuning.bossBaseHP
            state.bossMaxShield = Tuning.bossBaseShield
            state.bossShield = Tuning.bossBaseShield
        }
    }

    // MARK: - 台面搭建

    private func addEdge(from start: CGPoint, to end: CGPoint, color: UIColor = NeonPalette.cyan, glow: CGFloat = 5) {
        let node = SpriteFactory.neonLine(from: start, to: end, color: color, width: 2.4, glow: glow)
        node.physicsBody = SpriteFactory.edgeBody(from: start, to: end)
        tableRoot.addChild(node)
    }

    private func buildWalls() {
        let left = TableLayout.wallX
        let top = TableLayout.topY
        addEdge(from: CGPoint(x: -left, y: -600), to: CGPoint(x: -left, y: 470))
        addEdge(from: CGPoint(x: left, y: -600), to: CGPoint(x: left, y: 470))
        addEdge(from: CGPoint(x: -left, y: -600), to: CGPoint(x: -74, y: -600))
        addEdge(from: CGPoint(x: 74, y: -600), to: CGPoint(x: left, y: -600))

        let arch: [CGPoint] = [
            CGPoint(x: -left, y: 470), CGPoint(x: -302, y: 548), CGPoint(x: -226, y: 592),
            CGPoint(x: -116, y: 622), CGPoint(x: 0, y: top + 22), CGPoint(x: 116, y: 622),
            CGPoint(x: 226, y: 592), CGPoint(x: 302, y: 548), CGPoint(x: left, y: 470)
        ]
        for i in 0..<(arch.count - 1) {
            addEdge(from: arch[i], to: arch[i + 1], color: NeonPalette.magenta, glow: 8)
        }

        // 右侧发球通道：球从底部射入，越过 y=320 后进入主台面。
        addEdge(from: CGPoint(x: 270, y: -600), to: CGPoint(x: 270, y: 320), color: NeonPalette.amber)
        addEdge(from: CGPoint(x: 270, y: 320), to: CGPoint(x: 316, y: 392), color: NeonPalette.amber)

        // 底部内外侧道：外侧道通向掉落区，内侧道把球顺到挡板根部。
        addEdge(from: CGPoint(x: -left, y: -396), to: CGPoint(x: -280, y: -468), color: NeonPalette.violet)
        addEdge(from: CGPoint(x: -280, y: -468), to: CGPoint(x: -252, y: -566), color: NeonPalette.violet)
        addEdge(from: CGPoint(x: -238, y: -466), to: CGPoint(x: -172, y: -518), color: NeonPalette.cyan)
        addEdge(from: CGPoint(x: -172, y: -518), to: CGPoint(x: -152, y: -566), color: NeonPalette.cyan)

        addEdge(from: CGPoint(x: left, y: -396), to: CGPoint(x: 280, y: -468), color: NeonPalette.violet)
        addEdge(from: CGPoint(x: 280, y: -468), to: CGPoint(x: 252, y: -566), color: NeonPalette.violet)
        addEdge(from: CGPoint(x: 238, y: -466), to: CGPoint(x: 172, y: -518), color: NeonPalette.cyan)
        addEdge(from: CGPoint(x: 172, y: -518), to: CGPoint(x: 152, y: -566), color: NeonPalette.cyan)

        let laneGuides = [
            (CGPoint(x: -44, y: 536), CGPoint(x: -44, y: 600)),
            (CGPoint(x: -22, y: 540), CGPoint(x: -22, y: 606)),
            (CGPoint(x: 22, y: 540), CGPoint(x: 22, y: 606)),
            (CGPoint(x: 44, y: 536), CGPoint(x: 44, y: 600))
        ]
        for guide in laneGuides {
            addEdge(from: guide.0, to: guide.1, color: NeonPalette.ice, glow: 3)
        }
    }

    private func buildSlingshots() {
        for isLeft in [true, false] {
            let x: CGFloat = isLeft ? -224 : 224
            let points = isLeft
                ? [CGPoint(x: -46, y: 32), CGPoint(x: 44, y: 20), CGPoint(x: 12, y: -50)]
                : [CGPoint(x: 46, y: 32), CGPoint(x: -44, y: 20), CGPoint(x: -12, y: -50)]
            let path = CGMutablePath()
            path.move(to: points[0])
            path.addLine(to: points[1])
            path.addLine(to: points[2])
            path.closeSubpath()

            let sling = SKShapeNode(path: path)
            sling.position = CGPoint(x: x, y: -428)
            sling.fillColor = (isLeft ? NeonPalette.cyan : NeonPalette.magenta).withAlphaComponent(0.22)
            sling.strokeColor = isLeft ? NeonPalette.cyan : NeonPalette.magenta
            sling.lineWidth = 3
            sling.glowWidth = 10
            sling.userData = ["kind": isLeft ? "slingLeft" : "slingRight"]
            let body = SKPhysicsBody(polygonFrom: path)
            body.isDynamic = false
            body.categoryBitMask = PhysicsCategory.wall
            body.collisionBitMask = PhysicsCategory.ball
            body.contactTestBitMask = PhysicsCategory.ball
            body.restitution = 0.95
            sling.physicsBody = body
            tableRoot.addChild(sling)
        }
    }

    private func buildFlippers() {
        let left = FlipperNode(isLeft: true, position: TableLayout.leftFlipper)
        let right = FlipperNode(isLeft: false, position: TableLayout.rightFlipper)
        flippers = [left, right]
        flippers.forEach { tableRoot.addChild($0) }
    }

    private func buildBumpers() {
        let colors = [NeonPalette.cyan, NeonPalette.magenta, NeonPalette.amber]
        bumpers = TableLayout.bumpers.enumerated().map { index, point in
            let bumper = BumperNode(position: point, color: colors[index % colors.count])
            tableRoot.addChild(bumper)
            return bumper
        }
    }

    private func buildTargets() {
        targets = TableLayout.dropTargets.map { point in
            let target = DropTargetNode(position: point)
            tableRoot.addChild(target)
            return target
        }
    }

    private func buildSpinner() {
        spinner = SpinnerNode(position: CGPoint(x: 186, y: 322))
        tableRoot.addChild(spinner)
        addEdge(from: CGPoint(x: 128, y: 404), to: CGPoint(x: 238, y: 214), color: NeonPalette.violet, glow: 3)
        addEdge(from: CGPoint(x: 158, y: 420), to: CGPoint(x: 268, y: 230), color: NeonPalette.violet, glow: 3)
    }

    private func buildPortal() {
        portal = PortalNode()
        tableRoot.addChild(portal)
    }

    private func buildKickback() {
        kickback = KickbackNode()
        kickback.charge()
        state?.kickbackReady = true
        tableRoot.addChild(kickback)
    }

    private func buildLanes() {
        let kinds = ["laneC", "laneY", "laneB"]
        let letters = ["C", "Y", "B"]
        for (index, point) in TableLayout.multiplierLanes.enumerated() {
            let sensor = SKShapeNode(rectOf: CGSize(width: 38, height: 16), cornerRadius: 4)
            sensor.position = point
            sensor.fillColor = NeonPalette.amber.withAlphaComponent(0.18)
            sensor.strokeColor = NeonPalette.amber
            sensor.lineWidth = 1.8
            sensor.userData = ["kind": kinds[index], "id": kinds[index]]
            let body = SKPhysicsBody(rectangleOf: CGSize(width: 38, height: 16))
            body.isDynamic = false
            body.categoryBitMask = PhysicsCategory.sensor
            body.collisionBitMask = 0
            body.contactTestBitMask = PhysicsCategory.ball
            sensor.physicsBody = body
            tableRoot.addChild(sensor)
            laneSensors.append(sensor)

            let label = SpriteFactory.label(letters[index], size: 15, color: NeonPalette.amber)
            label.position = point
            tableRoot.addChild(label)
        }
    }

    private func buildOrbit() {
        for i in 0..<9 {
            let t = CGFloat(i) / 8
            let point = CGPoint(x: -288 + 576 * t, y: 492 + 112 * sin(.pi * t))
            let sensor = SKShapeNode(circleOfRadius: 22)
            sensor.position = point
            sensor.fillColor = NeonPalette.cyan.withAlphaComponent(0.05)
            sensor.strokeColor = NeonPalette.cyan.withAlphaComponent(0.22)
            sensor.lineWidth = 1
            sensor.userData = ["kind": "orbit", "id": "orbit_\(i)"]
            let body = SKPhysicsBody(circleOfRadius: 22)
            body.isDynamic = false
            body.categoryBitMask = PhysicsCategory.sensor
            body.collisionBitMask = 0
            body.contactTestBitMask = PhysicsCategory.ball
            sensor.physicsBody = body
            tableRoot.addChild(sensor)
            orbitSensors.append(sensor)
        }
    }

    private func buildDrainShield() {
        shieldLine = SpriteFactory.neonLine(from: CGPoint(x: -74, y: -600),
                                            to: CGPoint(x: 74, y: -600),
                                            color: NeonPalette.lime, width: 5, glow: 14)
        shieldLine.alpha = 0
        tableRoot.addChild(shieldLine)
    }

    private func buildBoss() {
        boss = BossNode()
        tableRoot.addChild(boss!)
        refreshBossDisplay()
    }

    // MARK: - 帧更新

    override func update(_ currentTime: TimeInterval) {
        guard !gameEnded else { return }
        let dt = lastUpdate == 0 ? 1.0 / 60.0 : min(currentTime - lastUpdate, 1.0 / 30.0)
        lastUpdate = currentTime
        guard dt > 0 else { return }

        elapsed += dt
        background.update(dt)
        flippers.forEach { $0.update(dt) }
        applyFlipperKicks()
        updateCharging(dt)
        updateTimers(dt)
        checkDrains()
    }

    private func updateCharging(_ dt: TimeInterval) {
        guard isCharging else { return }
        charge = min(1, charge + CGFloat(dt / Tuning.chargeSeconds))
        state?.charge = charge
    }

    private func updateTimers(_ dt: TimeInterval) {
        guard let state else { return }

        if shieldRemaining > 0 {
            shieldRemaining = max(0, shieldRemaining - dt)
            shieldLine.alpha = shieldRemaining > 0 ? (0.55 + 0.35 * CGFloat(sin(elapsed * 18))) : 0
            state.shieldRemaining = shieldRemaining
        }

        if state.isOverdrive {
            state.overdriveRemaining = max(0, state.overdriveRemaining - dt)
            if state.overdriveRemaining <= 0 { endOverdrive() }
        }

        if mode == .timeAttack {
            let remaining = Double(state.timeRemaining) - dt
            if remaining <= 0 {
                state.timeRemaining = 0
                endGame()
            } else {
                state.timeRemaining = Int(ceil(remaining))
            }
        }

        if mode == .bossRaid {
            empClock += dt
            if empClock >= Tuning.empInterval {
                empClock = 0
                triggerEMP()
            }
        }
    }

    private func applyFlipperKicks() {
        guard let state, !state.isTilted else { return }
        for ball in balls {
            guard !ball.isCaptured, let body = ball.physicsBody else { continue }
            for flipper in flippers {
                guard flipper.isPressed else { continue }
                let tip = flipper.tipPoint()
                let distance = hypot(ball.position.x - tip.x, ball.position.y - tip.y)
                guard distance < 88, ball.position.y > -565,
                      elapsed - ball.lastFlipperKick > 0.12 else { continue }
                ball.lastFlipperKick = elapsed
                let dx = flipper.isLeft ? 0.36 : -0.36
                body.applyImpulse(CGVector(dx: dx * Tuning.flipperImpulse,
                                           dy: Tuning.flipperImpulse))
                audio.play(.flipper, volume: 0.55)
                haptic(.light)
                state.bumpCombo()
            }
        }
    }

    private func checkDrains() {
        let drained = balls.filter { $0.position.y < TableLayout.drainY }
        for ball in drained {
            if shieldRemaining > 0 {
                ball.position = TableLayout.launchSpawn
                ball.physicsBody?.velocity = .zero
                ball.physicsBody?.applyImpulse(CGVector(dx: 0, dy: 2.4))
                shieldRemaining = 0
                shieldLine.alpha = 0
                state?.shieldRemaining = 0
                state?.postBanner("SHIELD SAVE!", color: "#6BFF4D", size: 34)
                audio.play(.kickback, pitch: 1.2)
                continue
            }
            handleDrain(ball)
        }

        if balls.isEmpty && hasLaunched && !gameEnded && mode != .timeAttack {
            endGame()
        }
    }

    private func handleDrain(_ ball: BallNode) {
        ball.removeFromParent()
        balls.removeAll { $0 === ball }
        audio.play(.drain, volume: 0.5)

        if mode == .timeAttack {
            state?.timeRemaining = max(0, (state?.timeRemaining ?? 0) - Tuning.timeAttackDrainPenalty)
            state?.resetCombo()
            state?.postBanner("-\(Tuning.timeAttackDrainPenalty) SEC", color: "#FF2BB8", size: 36)
            scheduleRespawn()
            return
        }

        state?.ballsRemaining = max(0, (state?.ballsRemaining ?? 0) - 1)
        state?.resetCombo()
        state?.nudgeCount = 0
        state?.isTilted = false
        tiltOverlay?.removeFromParent()
        tiltOverlay = nil
        flippers.forEach { $0.setPressed(false) }
        leftTouches.removeAll()
        rightTouches.removeAll()

        if (state?.ballsRemaining ?? 0) > 0 { scheduleRespawn() }
    }

    private func scheduleRespawn() {
        run(.sequence([
            .wait(forDuration:0.55),
            .run { [weak self] in
                guard let self, !self.gameEnded else { return }
                self.spawnBall(power: 0.72)
            }
        ]))
    }

    // MARK: - 发球与多球

    func beginCharge() {
        guard !gameEnded, balls.isEmpty || mode == .timeAttack else { return }
        isCharging = true
    }

    func releaseCharge() {
        guard isCharging else { return }
        isCharging = false
        let power = max(0.15, charge)
        charge = 0
        state?.charge = 0
        spawnBall(power: power)
    }

    private func spawnBall(power: CGFloat) {
        let ball = BallNode(skin: manager.selectedSkin)
        ball.position = TableLayout.launchSpawn
        tableRoot.addChild(ball)
        balls.append(ball)
        hasLaunched = true
        let impulse = Tuning.launchImpulseMin + (Tuning.launchImpulseMax - Tuning.launchImpulseMin) * power
        ball.physicsBody?.applyImpulse(CGVector(dx: 0, dy: impulse))
        audio.play(.launch, volume: 0.7)

        let duration = UpgradeKind.shieldDuration.numericValue(level: manager.level(for: .shieldDuration))
        shieldRemaining = duration
        state?.shieldRemaining = duration
        shieldLine.alpha = 0.7
    }

    private func spawnExtraBall(at point: CGPoint, impulse: CGVector) {
        let ball = BallNode(skin: manager.selectedSkin)
        ball.position = point
        tableRoot.addChild(ball)
        balls.append(ball)
        ball.physicsBody?.applyImpulse(impulse)
    }

    // MARK: - 碰撞分发

    func didBegin(_ contact: SKPhysicsContact) {
        let maskA = contact.bodyA.categoryBitMask
        let maskB = contact.bodyB.categoryBitMask
        let ballBody: SKPhysicsBody?
        let otherBody: SKPhysicsBody?
        if maskA & PhysicsCategory.ball != 0 {
            ballBody = contact.bodyA
            otherBody = contact.bodyB
        } else if maskB & PhysicsCategory.ball != 0 {
            ballBody = contact.bodyB
            otherBody = contact.bodyA
        } else {
            return
        }
        guard let ballBody, let otherBody,
              let ball = ballBody.node as? BallNode,
              let node = otherBody.node, !ball.isCaptured else { return }

        let otherMask = otherBody.categoryBitMask
        if otherMask & PhysicsCategory.bumper != 0, let bumper = node as? BumperNode {
            handleBumper(ball, bumper)
        } else if otherMask & PhysicsCategory.target != 0, let target = node as? DropTargetNode {
            handleTarget(ball, target)
        } else if otherMask & PhysicsCategory.boss != 0 {
            handleBossHit(ball)
        } else if otherMask & PhysicsCategory.sensor != 0 {
            if let kind = node.userData?["kind"] as? String {
                handleSensor(kind: kind, ball: ball, node: node)
            }
        } else if otherMask & PhysicsCategory.wall != 0 {
            if let kind = node.userData?["kind"] as? String {
                handleSling(kind: kind, ball: ball, node: node)
            } else if canFire(ball, "wall", 0.10) {
                audio.play(.uiClick, pitch: 1.4, volume: 0.16)
                background.impact(at: ball.position, strength: 0.25)
            }
        }
    }

    private func canFire(_ ball: BallNode, _ key: String, _ cooldown: TimeInterval = Tuning.sensorCooldown) -> Bool {
        if let last = ball.sensorTimes[key], elapsed - last < cooldown { return false }
        ball.sensorTimes[key] = elapsed
        return true
    }

    private func award(_ base: Int) {
        guard let state else { return }
        let gained = state.addScore(base)
        if state.score >= 10000 { unlock("score_10000") }
        if state.combo >= 12 { unlock("combo_twelve") }
        _ = gained
    }

    private func handleBumper(_ ball: BallNode, _ bumper: BumperNode) {
        guard canFire(ball, "bumper_\(ObjectIdentifier(bumper))", 0.10) else { return }
        bumper.hit()
        state?.bumpCombo()
        award(120)
        let direction = ball.physicsBody?.velocity.normalized() ?? CGVector(dx: 0, dy: 1)
        ball.physicsBody?.applyImpulse(direction.scaled(Tuning.bumperImpulse))
        let index = bumpers.firstIndex { $0 === bumper } ?? 0
        let effect: SynthSoundManager.Effect = [.bumperLow, .bumperMid, .bumperHigh][index % 3]
        audio.play(effect, pitch: 1 + Float(state?.combo ?? 0) * 0.02)
        haptic(.medium)
        tableRoot.addChild(ParticleFX.shockwave(at: bumper.position, color: bumper.color))
        background.impact(at: bumper.position, strength: 1)
        if index == 0 {
            kickback.charge()
            state?.kickbackReady = true
        }
    }

    private func handleTarget(_ ball: BallNode, _ target: DropTargetNode) {
        guard !target.isDown, canFire(ball, "target_\(ObjectIdentifier(target))") else { return }
        target.knockDown()
        state?.bumpCombo()
        award(500)
        audio.play(.target)
        haptic(.light)
        tableRoot.addChild(ParticleFX.burst(at: target.position, color: NeonPalette.amber, count: 8))
        damageBossShield(14)
        addOverdrive(0.08)
        if targets.allSatisfy({ $0.isDown }) { allTargetsDown() }
    }

    private func allTargetsDown() {
        award(2500)
        addOverdrive(0.25)
        kickback.charge()
        state?.kickbackReady = true
        damageBossShield(25)
        state?.postBanner("HACK COMPLETE +2500", color: "#FFC23D", size: 34)
        audio.play(.achievement)
        for target in targets { target.resetTarget() }
    }

    private func handleSling(kind: String, ball: BallNode, node: SKNode) {
        guard canFire(ball, kind, 0.15) else { return }
        let isLeft = kind == "slingLeft"
        ball.physicsBody?.applyImpulse(CGVector(dx: isLeft ? 0.55 : -0.55, dy: 0.85))
        award(60)
        state?.bumpCombo()
        audio.play(.bumperHigh, pitch: 1.3, volume: 0.4)
        tableRoot.addChild(ParticleFX.burst(at: ball.position,
                                            color: isLeft ? NeonPalette.cyan : NeonPalette.magenta,
                                            count: 6, speed: 90))
        background.impact(at: ball.position, strength: 0.5)
    }

    private func handleSensor(kind: String, ball: BallNode, node: SKNode) {
        switch kind {
        case "orbit":
            guard canFire(ball, "orbit", 2.4) else { return }
            let dx: CGFloat = ball.position.x < 0 ? 0.78 : -0.78
            ball.physicsBody?.applyImpulse(CGVector(dx: dx, dy: 0.62).normalized().scaled(Tuning.orbitImpulse))
            award(800)
            damageBossShield(6)
            state?.postBanner("ORBIT x2", color: "#19E7FF", size: 38)
            audio.play(.orbit)
            background.impact(at: ball.position, strength: 1.2)

        case "portalEntry":
            guard canFire(ball, "portal", 2.0) else { return }
            captureIntoPortal(ball)

        case "spinner":
            guard canFire(ball, "spinner", 0.10) else { return }
            let speed = ball.physicsBody?.velocity.length ?? 0
            let turns = max(2, min(14, Int(speed / 130) + 2))
            spinner.spin(times: turns)
            state?.bumpCombo()
            award(turns * 45)
            damageBossShield(4)
            audio.play(.spinner, pitch: min(2, 0.8 + Float(turns) * 0.08))
            if turns >= 8 { state?.postBanner("SPIN x\(turns)", color: "#B14CFF", size: 30) }

        case "laneC", "laneY", "laneB":
            guard canFire(ball, kind, 2.0) else { return }
            award(300)
            damageBossShield(8)
            state?.litLanes.insert(kind)
            audio.play(.bumperMid, pitch: kind == "laneC" ? 1 : kind == "laneY" ? 1.2 : 1.4)
            if state?.litLanes.count == 3 { lightAllLanes() }

        case "kickback":
            guard kickback.consume() else { return }
            ball.physicsBody?.applyImpulse(CGVector(dx: 0.12, dy: Tuning.kickbackImpulse))
            award(600)
            state?.kickbackReady = false
            state?.postBanner("KICKBACK!", color: "#6BFF4D", size: 34)
            audio.play(.kickback)
            haptic(.heavy)
            tableRoot.addChild(ParticleFX.burst(at: ball.position, color: NeonPalette.lime, count: 18))

        default:
            break
        }
    }

    private func lightAllLanes() {
        guard let state else { return }
        state.multiplier = min(Tuning.maxMultiplier, state.multiplier + 1)
        state.postBanner("CYBER x\(state.multiplier)!", color: "#FFC23D", size: 46)
        award(1500)
        addOverdrive(0.20)
        audio.play(.achievement)
        unlock("cyber_multiplier")
        run(.sequence([
            .wait(forDuration:0.5),
            .run { [weak self] in self?.state?.litLanes.removeAll() }
        ]))
    }

    private func captureIntoPortal(_ ball: BallNode) {
        ball.isCaptured = true
        ball.physicsBody?.isDynamic = false
        ball.physicsBody?.velocity = .zero
        portal.setCaptured(true)
        audio.play(.portalIn)
        state?.portalUses += 1
        if state?.portalUses ?? 0 >= 3 { unlock("portal_master") }
        tableRoot.addChild(ParticleFX.burst(at: TableLayout.portalEntry, color: NeonPalette.violet, count: 20, speed: 110))
        haptic(.medium)

        ball.run(.sequence([
            .move(to: TableLayout.portalEntry, duration: 0.12),
            .wait(forDuration:Tuning.portalCapture),
            .run { [weak self, weak ball] in
                guard let self, let ball else { return }
                ball.position = TableLayout.portalExit
                ball.physicsBody?.isDynamic = true
                let direction = CGVector(dx: 0.34, dy: 0.94).normalized()
                ball.physicsBody?.applyImpulse(direction.scaled(Tuning.portalExitImpulse))
                self.portal.setCaptured(false)
                self.audio.play(.portalOut)
                self.state?.postBanner("PORTAL BOOST!", color: "#B14CFF", size: 42)
                self.award(800)
                self.damageBossShield(10)
                self.background.impact(at: TableLayout.portalExit, strength: 2)
                self.tableRoot.addChild(ParticleFX.shockwave(at: TableLayout.portalExit, color: NeonPalette.cyan))
            }
        ]))
    }

    // MARK: - Boss

    private func handleBossHit(_ ball: BallNode) {
        guard mode == .bossRaid, canFire(ball, "boss", 0.55) else { return }
        if shieldBroken {
            award(2400)
            state?.bossHP = max(0, (state?.bossHP ?? 0) - 260)
            boss?.hitFlash()
            audio.play(.bossHit)
            haptic(.heavy)
            tableRoot.addChild(ParticleFX.burst(at: ball.position, color: NeonPalette.magenta, count: 22, speed: 210))
            background.impact(at: ball.position, strength: 3)
            refreshBossDisplay()
            if state?.bossHP == 0 { defeatBoss() }
        } else {
            damageBossShield(6)
            audio.play(.target, pitch: 0.8)
        }
        let direction = ball.physicsBody?.velocity.normalized() ?? CGVector(dx: 0, dy: -1)
        ball.physicsBody?.applyImpulse(direction.scaled(0.5))
    }

    private func damageBossShield(_ amount: Int) {
        guard mode == .bossRaid, let state, !shieldBroken else { return }
        state.bossShield = max(0, state.bossShield - amount)
        refreshBossDisplay()
        if state.bossShield == 0 {
            shieldBroken = true
            state.postBanner("SHIELD DOWN · HIT THE CORE", color: "#FF2BB8", size: 34)
            audio.play(.overdrive, volume: 0.5)
        }
    }

    private func refreshBossDisplay() {
        guard let state else { return }
        boss?.update(hp: state.bossHP,
                     maxHP: state.bossMaxHP,
                     shield: state.bossShield,
                     maxShield: state.bossMaxShield)
    }

    private func triggerEMP() {
        guard let state else { return }
        audio.play(.emp)
        state.postBanner("EMP INTERFERENCE", color: "#FF2BB8", size: 40)
        boss?.empFlash()
        haptic(.heavy)

        for _ in 0..<9 {
            let height = CGFloat.random(in: 4...22)
            let strip = SKShapeNode(rectOf: CGSize(width: TableLayout.size.width, height: height))
            strip.position = CGPoint(x: 0, y: CGFloat.random(in: -560...560))
            strip.fillColor = (Bool.random() ? NeonPalette.cyan : NeonPalette.magenta).withAlphaComponent(0.22)
            strip.strokeColor = .clear
            strip.zPosition = 90
            addChild(strip)
            strip.run(.sequence([.wait(forDuration:0.08), .fadeAlpha(to:0, duration: 0.18), .removeFromParent()]))
        }
        tableRoot.run(.sequence([
            .move(by: CGVector(dx: 8, dy: 0), duration: 0.04),
            .move(by: CGVector(dx: -16, dy: 4), duration: 0.06),
            .move(by: CGVector(dx: 8, dy: -4), duration: 0.05)
        ]))
    }

    private func defeatBoss() {
        guard let state else { return }
        audio.play(.bossExplosion)
        boss?.defeatFlash()
        tableRoot.addChild(ParticleFX.shockwave(at: TableLayout.bossCenter, color: NeonPalette.magenta, radius: 40))
        tableRoot.addChild(ParticleFX.burst(at: TableLayout.bossCenter, color: NeonPalette.cyan, count: 40, speed: 280))
        unlock("first_boss")

        let phase = state.bossPhase
        let baseReward = 800 + 400 * phase
        let bonus = UpgradeKind.creditBonus.numericValue(level: manager.level(for: .creditBonus))
        let reward = Int(Double(baseReward) * bonus)
        manager.addCredits(reward)
        state.showToast("BOSS DEFEATED · +\(reward) CREDITS")

        state.bossPhase += 1
        state.bossMaxHP = Tuning.bossBaseHP + (state.bossPhase - 1) * 450
        state.bossHP = state.bossMaxHP
        state.bossMaxShield = Tuning.bossBaseShield + (state.bossPhase - 1) * 20
        state.bossShield = state.bossMaxShield
        state.postBanner("PHASE \(state.bossPhase) ONLINE", color: "#B14CFF", size: 44)
        shieldBroken = false
        empClock = 0
        boss?.removeFromParent()
        boss = BossNode()
        tableRoot.addChild(boss!)
        refreshBossDisplay()
    }

    // MARK: - 过载 / 晃台

    private func addOverdrive(_ amount: Float64) {
        guard let state, !state.isOverdrive else { return }
        let efficiency = 1 + UpgradeKind.overdriveEfficiency.numericValue(level: manager.level(for: .overdriveEfficiency))
        state.addOverdrive(amount * efficiency)
        if state.overdriveProgress >= 1 { triggerOverdrive() }
    }

    private func triggerOverdrive() {
        guard let state, !state.isOverdrive else { return }
        state.isOverdrive = true
        state.overdriveProgress = 0
        state.overdriveRemaining = Tuning.overdriveDuration
        state.postBanner("CYBER OVERDRIVE!", color: "#FF2BB8", size: 50)
        audio.play(.overdrive)
        unlock("first_multiball")
        haptic(.heavy)

        spawnExtraBall(at: CGPoint(x: -40, y: -180),
                       impulse: CGVector(dx: -0.45, dy: 2.5).normalized().scaled(2.4))
        spawnExtraBall(at: CGPoint(x: 60, y: -240),
                       impulse: CGVector(dx: 0.55, dy: 2.5).normalized().scaled(2.4))
    }

    private func endOverdrive() {
        guard let state else { return }
        state.isOverdrive = false
        state.overdriveRemaining = 0
        state.overdriveProgress = 0
        state.postBanner("OVERDRIVE OFFLINE", color: "#19E7FF", size: 28)
    }

    func nudge(_ direction: Double) {
        guard let state, !state.isTilted, !gameEnded else { return }
        state.nudgeCount += 1
        if state.nudgeCount >= Tuning.tiltLimit {
            triggerTilt()
            return
        }
        for ball in balls where !ball.isCaptured {
            ball.physicsBody?.applyImpulse(CGVector(dx: CGFloat(direction) * Tuning.nudgeImpulse, dy: 0.04))
        }
        state.postBanner("NUDGE \(state.nudgeCount)/3", color: "#FFC23D", size: 26)
        audio.play(.uiClick, pitch: 0.7, volume: 0.4)
        haptic(.light)
    }

    private func triggerTilt() {
        guard let state else { return }
        state.isTilted = true
        state.postBanner("TILT!", color: "#FF3B48", size: 58)
        audio.play(.tilt)
        haptic(.heavy)
        flippers.forEach { $0.setPressed(false) }
        leftTouches.removeAll()
        rightTouches.removeAll()

        let overlay = SKShapeNode(rectOf: TableLayout.size)
        overlay.fillColor = UIColor.red.withAlphaComponent(0.16)
        overlay.strokeColor = .clear
        overlay.zPosition = 80
        addChild(overlay)
        overlay.run(.repeatForever(.sequence([
            .fadeAlpha(to:0.55, duration: 0.22),
            .fadeAlpha(to:0.18, duration: 0.22)
        ])))
        tiltOverlay = overlay
    }

    // MARK: - 成就 / 结算

    private func unlock(_ id: String) {
        if manager.unlockAchievement(id), let achievement = Achievement.with(id: id) {
            state?.showToast("ACHIEVEMENT · \(achievement.title)  (在任务页领取)")
            audio.play(.achievement, volume: 0.5)
        }
    }

    private func endGame() {
        guard !gameEnded else { return }
        gameEnded = true
        guard let state else { return }
        let result = manager.settleScore(state.score, mode: mode)
        state.finalCredits = result.earned
        state.finalBest = result.best
        state.isNewBest = result.isNewBest
        state.isGameOver = true
        audio.play(.drain, pitch: 0.8)
    }

    private func haptic(_ style: UIImpactFeedbackGenerator.FeedbackStyle) {
        guard manager.hapticsEnabled else { return }
        UIImpactFeedbackGenerator(style: style).impactOccurred()
    }

    // MARK: - 触摸：挡板 / 蓄力 / 晃台

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        for touch in touches { handleTouchDown(touch) }
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        for touch in touches { handleTouchDown(touch) }
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        for touch in touches { handleTouchUp(touch) }
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        for touch in touches { handleTouchUp(touch) }
    }

    private func handleTouchDown(_ touch: UITouch) {
        let point = touch.location(in: self)
        let key = ObjectIdentifier(touch)

        if point.x > 300 && point.y < -360 {
            chargeTouches.insert(key)
            beginCharge()
            return
        }
        if point.y < -340 {
            if point.x < 0 { leftTouches.insert(key) } else { rightTouches.insert(key) }
            refreshFlippers()
        } else if point.y > 40 && point.y < 500 {
            nudge(point.x < 0 ? -1 : 1)
        }
    }

    private func handleTouchUp(_ touch: UITouch) {
        let key = ObjectIdentifier(touch)
        if chargeTouches.remove(key) != nil, chargeTouches.isEmpty {
            releaseCharge()
        }
        leftTouches.remove(key)
        rightTouches.remove(key)
        refreshFlippers()
    }

    private func refreshFlippers() {
        // 理论上 didMove 先建好挡板，但侧载环境下曾出现触摸事件早于场景初始化的竞态，
        // 这里加长度闸门，避免 flippers[1] 越界直接闪退。
        guard flippers.count == 2 else { return }
        guard let state, !state.isTilted else {
            flippers.forEach { $0.setPressed(false) }
            return
        }
        flippers[0].setPressed(!leftTouches.isEmpty)
        flippers[1].setPressed(!rightTouches.isEmpty)
    }
}
