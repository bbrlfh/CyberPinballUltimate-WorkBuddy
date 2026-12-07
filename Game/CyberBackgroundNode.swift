import Foundation
import CoreGraphics
import SpriteKit

/// 三套背景全部由 shape / label / 数学更新生成，无图片、无视频、无 plist 资源。
final class CyberBackgroundNode: SKNode {
    private let theme: BackgroundTheme
    private let size: CGSize

    private var gridLines: [SKShapeNode] = []
    private var scanlines: [SKShapeNode] = []
    private var rain: [(label: SKLabelNode, speed: CGFloat)] = []
    private var ripples: [SKShapeNode] = []
    private var nebulaRings: [SKShapeNode] = []

    private var elapsed: TimeInterval = 0
    private var rainMutation: TimeInterval = 0
    private var autoPulse: TimeInterval = 0
    private var energy: CGFloat = 1

    init(theme: BackgroundTheme, size: CGSize) {
        self.theme = theme
        self.size = size
        super.init()
        zPosition = -100
        addBackdrop()
        switch theme {
        case .nightCity: buildNightCity()
        case .dataRain: buildDataRain()
        case .pulsar: buildPulsar()
        }
    }

    required init?(coder aDecoder: NSCoder) { fatalError("init(coder:) not used") }

    private func addBackdrop() {
        let base = SKShapeNode(rectOf: size)
        base.fillColor = theme == .pulsar
            ? UIColor(red: 0.045, green: 0.012, blue: 0.09, alpha: 1)
            : UIColor(red: 0.012, green: 0.016, blue: 0.045, alpha: 1)
        base.strokeColor = .clear
        base.zPosition = -110
        addChild(base)
    }

    // MARK: - 夜之城

    private func buildNightCity() {
        let horizon: CGFloat = -110

        for x in stride(from: -size.width / 2, through: size.width / 2, by: 60) {
            let path = CGMutablePath()
            path.move(to: CGPoint(x: 0, y: horizon))
            path.addLine(to: CGPoint(x: x * 1.9, y: -size.height / 2))
            let line = SKShapeNode(path: path)
            line.strokeColor = NeonPalette.cyan.withAlphaComponent(0.28)
            line.lineWidth = 1
            line.blendMode = .add
            addChild(line)
        }

        for i in 0..<12 {
            let y = horizon - CGFloat(i) * 44
            let path = CGMutablePath()
            path.move(to: CGPoint(x: -size.width / 2, y: y))
            path.addLine(to: CGPoint(x: size.width / 2, y: y))
            let line = SKShapeNode(path: path)
            line.strokeColor = NeonPalette.magenta.withAlphaComponent(i % 3 == 0 ? 0.45 : 0.20)
            line.lineWidth = i % 3 == 0 ? 1.6 : 1
            line.blendMode = .add
            addChild(line)
            gridLines.append(line)
        }

        let skyline = SKNode()
        let heights: [CGFloat] = [110, 178, 132, 240, 160, 205, 118, 268, 146, 190, 128, 224, 156, 198]
        let step: CGFloat = 52
        for (index, height) in heights.enumerated() {
            let x = -size.width / 2 + 26 + CGFloat(index) * step
            let rect = CGRect(x: x - step * 0.42, y: horizon, width: step * 0.84, height: height)
            let building = SKShapeNode(rect: rect)
            building.fillColor = UIColor(red: 0.02, green: 0.025, blue: 0.075, alpha: 0.94)
            building.strokeColor = (index % 2 == 0 ? NeonPalette.cyan : NeonPalette.violet).withAlphaComponent(0.35)
            building.lineWidth = 1
            skyline.addChild(building)

            for row in stride(from: horizon + 14, through: horizon + height - 10, by: 18) {
                for column in stride(from: rect.minX + 8, through: rect.maxX - 8, by: 12) {
                    let lit = (index * 31 + Int(row) + Int(column)) % 5 < 2
                    let window = SKShapeNode(rect: CGRect(x: column, y: row, width: 5, height: 6))
                    window.fillColor = lit ? NeonPalette.cyan.withAlphaComponent(0.5) : UIColor(white: 0.15, alpha: 0.25)
                    window.strokeColor = .clear
                    skyline.addChild(window)
                }
            }
        }
        addChild(skyline)

        let glow = SKSpriteNode(texture: SpriteFactory.glowTexture(diameter: 300, color: NeonPalette.magenta))
        glow.position = CGPoint(x: 0, y: horizon - 20)
        glow.size = CGSize(width: 620, height: 260)
        glow.blendMode = .add
        glow.alpha = 0.10
        addChild(glow)

        for i in 0..<26 {
            let y = -size.height / 2 + CGFloat(i) * (size.height / 26)
            let path = CGMutablePath()
            path.move(to: CGPoint(x: -size.width / 2, y: y))
            path.addLine(to: CGPoint(x: size.width / 2, y: y))
            let line = SKShapeNode(path: path)
            line.strokeColor = UIColor.white.withAlphaComponent(0.045)
            line.lineWidth = 1
            addChild(line)
            scanlines.append(line)
        }
    }

    // MARK: - 数据暴雨

    private func buildDataRain() {
        let columns = 38
        let step = size.width / CGFloat(columns)
        for i in 0..<columns {
            let label = SpriteFactory.label(randomBits(), size: 15, color: NeonPalette.lime, font: "Menlo-Regular")
            label.position = CGPoint(x: -size.width / 2 + step * CGFloat(i) + step / 2,
                                     y: size.height / 2 - CGFloat(i % 9) * 90)
            label.alpha = 0.20 + CGFloat(i % 5) * 0.08
            addChild(label)
            rain.append((label, 150 + CGFloat(i % 7) * 55))
        }

        let haze = SKSpriteNode(texture: SpriteFactory.glowTexture(diameter: 256, color: NeonPalette.lime))
        haze.position = CGPoint(x: 0, y: -size.height / 2 + 180)
        haze.size = CGSize(width: 720, height: 420)
        haze.blendMode = .add
        haze.alpha = 0.07
        addChild(haze)
    }

    private func randomBits() -> String {
        let count = 14
        var value = ""
        for i in 0..<count {
            value.append((i + Int.random(in: 0...3)) % 2 == 0 ? "1" : "0")
            if i % 5 == 4 { value.append("\n") }
        }
        return value
    }

    // MARK: - 脉冲星云

    private func buildPulsar() {
        for radius in stride(from: CGFloat(90), through: 520, by: 86) {
            let ring = SKShapeNode(circleOfRadius: radius)
            ring.strokeColor = NeonPalette.violet.withAlphaComponent(0.13)
            ring.lineWidth = 1.4
            ring.blendMode = .add
            ring.position = CGPoint(x: 0, y: 40)
            addChild(ring)
            nebulaRings.append(ring)
        }

        let core = SKSpriteNode(texture: SpriteFactory.glowTexture(diameter: 320, color: NeonPalette.magenta))
        core.position = CGPoint(x: 0, y: 40)
        core.size = CGSize(width: 560, height: 560)
        core.blendMode = .add
        core.alpha = 0.16
        addChild(core)
    }

    // MARK: - 事件与更新

    func impact(at point: CGPoint, strength: CGFloat = 1) {
        energy = min(4.5, energy + strength * 0.75)
        guard theme == .pulsar else { return }
        spawnRipple(at: point, strong: true)
    }

    private func spawnRipple(at point: CGPoint, strong: Bool) {
        let radius: CGFloat = strong ? 12 : 7
        let ring = SKShapeNode(circleOfRadius: radius)
        ring.position = point
        ring.strokeColor = (strong ? NeonPalette.magenta : NeonPalette.violet).withAlphaComponent(strong ? 0.9 : 0.45)
        ring.fillColor = .clear
        ring.lineWidth = strong ? 3.5 : 1.6
        ring.glowWidth = strong ? 8 : 3
        ring.blendMode = .add
        addChild(ring)
        ripples.append(ring)
    }

    func update(_ dt: TimeInterval) {
        let step = min(dt, 1.0 / 30.0)
        elapsed += step
        energy = max(1, energy - CGFloat(step) * 1.4)

        switch theme {
        case .nightCity:
            for line in gridLines {
                let t = (line.position.y + 110) / (-520)
                let speed = 28 + max(0, min(1, t)) * 240
                var newY = line.position.y - speed * CGFloat(step) * energy
                if newY < -size.height / 2 { newY = -110 }
                line.position.y = newY
            }
            for (index, line) in scanlines.enumerated() {
                var y = line.position.y - 78 * CGFloat(step)
                if y < -size.height / 2 { y = size.height / 2 }
                line.position.y = y
                line.alpha = 0.7 + 0.3 * sin(elapsed * 3 + Double(index))
            }

        case .dataRain:
            rainMutation += step
            for (index, entry) in rain.enumerated() {
                var y = entry.label.position.y - entry.speed * CGFloat(step) * energy
                if y < -size.height / 2 - 120 {
                    y = size.height / 2 + 100
                    if index % 3 == 0 { entry.label.text = randomBits() }
                }
                entry.label.position.y = y
            }
            if rainMutation > 0.18 {
                rainMutation = 0
                if let random = rain.randomElement() { random.label.text = randomBits() }
            }

        case .pulsar:
            autoPulse += step
            if autoPulse > 2.4 {
                autoPulse = 0
                spawnRipple(at: CGPoint(x: 0, y: 40), strong: false)
            }
            for (index, ring) in nebulaRings.enumerated() {
                let pulse = 1 + 0.025 * sin(elapsed * 1.6 + Double(index) * 0.7)
                ring.setScale(pulse)
            }
            var surviving: [SKShapeNode] = []
            for ring in ripples {
                let scale = ring.xScale + CGFloat(step) * (2.4 * energy)
                ring.setScale(scale)
                ring.alpha = max(0, ring.alpha - CGFloat(step) * 0.60)
                if ring.alpha > 0.02 {
                    surviving.append(ring)
                } else {
                    ring.removeFromParent()
                }
            }
            ripples = surviving
        }
    }
}
