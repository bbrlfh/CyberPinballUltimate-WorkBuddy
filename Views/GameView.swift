import Foundation
import SwiftUI
import UIKit

// MARK: - 游戏主视图
struct GameView: View {
    @ObservedObject var manager = GameManager.shared
    @StateObject private var gs = GameState()
    let mode: GameMode
    let onFinish: () -> Void

    @State private var board = PebbleBoard(frame: .zero)
    @State private var showWin = false
    @State private var winAmount = 0

    var body: some View {
        ZStack {
            AppColors.purpleBottom.ignoresSafeArea()

            VStack(spacing: 0) {
                topBar
                boardHost
                bottomControls
            }
        }
        .onAppear {
            board.configure(mode: mode, manager: manager)
            board.onSettle = { slotMultiplier in
                let reward = max(1, gs.bet * slotMultiplier)
                winAmount = reward
                manager.addReward(reward)
                gs.lastWin = reward
                gs.round += 1
                withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                    showWin = true
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.1) {
                    withAnimation { showWin = false }
                }
            }
            SynthSoundManager.shared.setEnabled(manager.soundEnabled)
        }
        .overlay(
            Group {
                if showWin {
                    VStack {
                        Spacer().frame(height: 160)
                        Text("+\(winAmount)")
                            .font(.system(size: 44, weight: .black, design: .monospaced))
                            .foregroundColor(AppColors.gold)
                            .shadow(color: AppColors.goldDark, radius: 16)
                            .transition(.scale.combined(with: .opacity))
                        Spacer()
                    }
                    .allowsHitTesting(false)
                }
            }
        )
    }

    private var topBar: some View {
        HStack(spacing: 12) {
            Button(action: onFinish) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.white)
                    .frame(width: 36, height: 36)
                    .background(Color.black.opacity(0.3))
                    .clipShape(Circle())
            }
            CoinPill(value: manager.points)
            Spacer()
            Image(systemName: "bolt.fill")
                .foregroundColor(AppColors.gold)
            Text("\(mode == .crazy ? 58 : 99)")
                .font(.system(size: 17, weight: .black, design: .monospaced))
                .foregroundColor(AppColors.gold)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
    }

    private var boardHost: some View {
        PebbleBoardView(board: board)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .padding(.horizontal, 8)
            .shadow(color: .black.opacity(0.3), radius: 8)
    }

    private var bottomControls: some View {
        VStack(spacing: 14) {
            CoinPill(value: manager.coins)
            HStack(spacing: 16) {
                // 加倍控件
                HStack(spacing: 14) {
                    Button {
                        gs.bet = max(1, gs.bet - 1)
                        SynthSoundManager.shared.play(.click)
                    } label: {
                        Image(systemName: "minus")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.white)
                            .frame(width: 34, height: 34)
                            .background(AppColors.greenDark)
                            .clipShape(Circle())
                    }
                    VStack(spacing: 1) {
                        Text("加倍")
                            .font(.system(size: 10, weight: .bold, design: .monospaced))
                            .foregroundColor(.white.opacity(0.7))
                        Text("\(gs.bet)")
                            .font(.system(size: 26, weight: .black, design: .monospaced))
                            .foregroundColor(.white)
                    }
                    Button {
                        gs.bet = min(gs.bet + 1, 100)
                        SynthSoundManager.shared.play(.click)
                    } label: {
                        Image(systemName: "plus")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.white)
                            .frame(width: 34, height: 34)
                            .background(AppColors.greenDark)
                            .clipShape(Circle())
                    }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 9)
                .background(
                    Capsule().fill(AppColors.green.opacity(0.9))
                )

                // 发射按钮
                Button {
                    if !gs.isFiring {
                        gs.isFiring = true
                        board.launch { [weak self] in
                            DispatchQueue.main.async { self?.gs.isFiring = false }
                        }
                        SynthSoundManager.shared.play(.launch)
                    }
                } label: {
                    VStack(spacing: 2) {
                        Image(systemName: "circle.fill")
                            .font(.system(size: 20))
                            .foregroundColor(.white)
                        Text("发射")
                            .font(.system(size: 15, weight: .black, design: .monospaced))
                            .foregroundColor(.white)
                    }
                    .frame(width: 96, height: 64)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(LinearGradient(colors: [AppColors.orange, AppColors.goldDark],
                                                 startPoint: .top, endPoint: .bottom))
                    )
                    .shadow(color: AppColors.orange.opacity(0.6), radius: 10)
                    .opacity(gs.isFiring ? 0.6 : 1)
                }
                .buttonStyle(.plain)
                .disabled(gs.isFiring)
            }
        }
        .padding(.bottom, 20)
    }
}

// MARK: - SwiftUI 包装
struct PebbleBoardView: UIViewRepresentable {
    let board: PebbleBoard

    func makeUIView(context: Context) -> PebbleBoard {
        board.backgroundColor = .clear
        return board
    }

    func updateUIView(_ uiView: PebbleBoard, context: Context) {
        // 布局由 AutoLayout / 比例坐标自动处理
    }
}

// MARK: - 弹珠台核心（自研物理 + 全比例坐标）
final class PebbleBoard: UIView {

    // 弹珠
    private struct Ball {
        var x: CGFloat      // 归一化 0...1
        var y: CGFloat      // 归一化 0...1
        var vx: CGFloat     // 每秒归一化位移
        var vy: CGFloat
        var radius: CGFloat // 归一化半径（按宽度）
    }

    private struct Peg {
        var x: CGFloat
        var y: CGFloat
        var r: CGFloat
    }

    private struct Slot {
        var x0: CGFloat
        var x1: CGFloat
        var multiplier: Int
        var color: UIColor
    }

    // 配置
    private var mode: GameMode = .crazy
    private weak var manager: GameManager?
    var onSettle: ((Int) -> Void)?

    // 状态
    private var balls: [Ball] = []
    private var pegs: [Peg] = []
    private var slots: [Slot] = []
    private var displayLink: CADisplayLink?
    private var lastTime: CFTimeInterval = 0
    private var launchX: CGFloat = 0.5
    private var settledBall: Ball?

    private let gravity: CGFloat = 1.15   // 归一化重力（每秒）

    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        commonInit()
    }

    private func commonInit() {
        isOpaque = false
        backgroundColor = .clear
        // 用弱代理持有 target，避免 CADisplayLink → self 循环引用导致内存泄漏
        let proxy = WeakDisplayLinkTarget(self)
        let link = CADisplayLink(target: proxy, selector: #selector(WeakDisplayLinkTarget.tick(_:)))
        link.add(to: .main, forMode: .common)
        displayLink = link
    }

    deinit {
        displayLink?.invalidate()
    }

    @objc private func boardTick(_ link: CADisplayLink) {
        step(link)
    }

    // 让弱代理的 tick 转发到 boardTick
    @objc private final class WeakDisplayLinkTarget: NSObject {
        weak var target: PebbleBoard?
        init(_ target: PebbleBoard) { self.target = target }
        @objc func tick(_ link: CADisplayLink) {
            target?.boardTick(link)
        }
    }

    func configure(mode: GameMode, manager: GameManager) {
        self.mode = mode
        self.manager = manager
        buildBoard()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        buildBoard()
    }

    // 依据当前 bounds 用比例坐标重建台面——任何屏幕尺寸都自适应
    private func buildBoard() {
        guard bounds.width > 0, bounds.height > 0 else { return }

        // 钉子阵：交错排列
        pegs.removeAll()
        let rows = mode.pegRows
        let cols = 6
        let topInset: CGFloat = 0.10
        let bottomInset: CGFloat = 0.24
        let usableH = 1.0 - topInset - bottomInset
        let pegR: CGFloat = 0.012
        for row in 0..<rows {
            let y = topInset + usableH * CGFloat(row) / CGFloat(max(1, rows - 1))
            let offset = (row % 2 == 0) ? 0 : 0.5 / CGFloat(cols)
            for col in 0..<cols {
                let x = 0.08 + 0.84 * (CGFloat(col) + 0.5) / CGFloat(cols) + offset
                if x > 0.04 && x < 0.96 {
                    pegs.append(Peg(x: x, y: y, r: pegR))
                }
            }
        }

        // 底部槽位
        slots.removeAll()
        let multipliers = mode.slotMultipliers
        let slotTop: CGFloat = 0.78
        let slotW: CGFloat = 0.88 / CGFloat(multipliers.count)
        let xStart: CGFloat = 0.06
        let palette: [UIColor] = [
            UIColor.systemPurple, UIColor.systemBlue, UIColor.systemTeal,
            UIColor.systemRed, UIColor.systemTeal, UIColor.systemBlue, UIColor.systemPurple,
            UIColor.systemIndigo, UIColor.systemPink
        ]
        for (i, mult) in multipliers.enumerated() {
            slots.append(Slot(
                x0: xStart + slotW * CGFloat(i),
                x1: xStart + slotW * CGFloat(i + 1),
                multiplier: mult,
                color: palette[min(i, palette.count - 1)]
            ))
        }
        setNeedsDisplay()
    }

    // 发射：从顶部随机位置落下
    func launch(completion: (() -> Void)? = nil) {
        let ball = Ball(
            x: 0.42 + CGFloat.random(in: 0...0.16),
            y: 0.02,
            vx: CGFloat.random(in: -0.06...0.06),
            vy: 0.08,
            radius: 0.020
        )
        balls.append(ball)
        lastTime = 0
        launchCompletion = completion
    }

    private var launchCompletion: (() -> Void)?

    @objc private func step(_ link: CADisplayLink) {
        guard !balls.isEmpty else {
            lastTime = 0
            return
        }
        if lastTime == 0 {
            lastTime = link.timestamp
            return
        }
        var dt = CGFloat(link.timestamp - lastTime)
        lastTime = link.timestamp
        dt = min(dt, 1.0 / 30.0)   // 防止后台切回时大跳

        let aspect = bounds.width / bounds.height

        for i in balls.indices {
            // 重力
            balls[i].vy += gravity * dt
            balls[i].x += balls[i].vx * dt
            balls[i].y += balls[i].vy * dt

            // 左右墙反弹（按归一化宽度）
            if balls[i].x - balls[i].radius < 0.02 {
                balls[i].x = 0.02 + balls[i].radius
                balls[i].vx = abs(balls[i].vx) * 0.82
            }
            if balls[i].x + balls[i].radius > 0.98 {
                balls[i].x = 0.98 - balls[i].radius
                balls[i].vx = -abs(balls[i].vx) * 0.82
            }

            // 与钉子碰撞
            for peg in pegs {
                let dx = (balls[i].x - peg.x) * aspect
                let dy = balls[i].y - peg.y
                let dist = sqrt(dx * dx + dy * dy)
                let minDist = balls[i].radius * aspect + peg.r * aspect
                if dist < minDist && dist > 0.0001 {
                    let nx = dx / dist
                    let ny = dy / dist
                    let overlap = minDist - dist
                    balls[i].x += nx * overlap / aspect
                    balls[i].y += ny * overlap
                    // 反射速度
                    let dot = balls[i].vx * nx / aspect + balls[i].vy * ny
                    if dot < 0 {
                        balls[i].vx -= 1.7 * dot * nx * aspect
                        balls[i].vy -= 1.7 * dot * ny
                        // 加一点随机扰动，避免卡住
                        balls[i].vx += CGFloat.random(in: -0.02...0.02)
                    }
                }
            }

            // 落入槽位
            if balls[i].y >= 0.80 {
                let slotIndex = slots.firstIndex(where: { balls[i].x >= $0.x0 && balls[i].x < $0.x1 })
                    ?? (slots.count / 2)
                let mult = slots[slotIndex].multiplier
                onSettle?(mult)
                balls[i].y = 2.0   // 标记移除
            }
        }

        balls.removeAll { $0.y > 1.5 }
        setNeedsDisplay()

        if balls.isEmpty {
            launchCompletion?()
            launchCompletion = nil
        }
    }

    override func draw(_ rect: CGRect) {
        guard let ctx = UIGraphicsGetCurrentContext() else { return }
        let w = bounds.width
        let h = bounds.height

        // 背景渐变（蓝色瓷砖感）
        let bg = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(),
                            colors: [UIColor(red: 0.08, green: 0.55, blue: 0.85, alpha: 1).cgColor,
                                     UIColor(red: 0.12, green: 0.32, blue: 0.70, alpha: 1).cgColor] as CFArray,
                            locations: [0, 1])!
        ctx.drawLinearGradient(bg, start: CGPoint(x: 0, y: 0),
                               end: CGPoint(x: 0, y: h), options: [])

        // 网格线
        ctx.setStrokeColor(UIColor.white.withAlphaComponent(0.08).cgColor)
        ctx.setLineWidth(1)
        let grid: CGFloat = 26
        for x in stride(from: 0, through: w, by: grid) {
            ctx.move(to: CGPoint(x: x, y: 0)); ctx.addLine(to: CGPoint(x: x, y: h))
        }
        for y in stride(from: 0, through: h, by: grid) {
            ctx.move(to: CGPoint(x: 0, y: y)); ctx.addLine(to: CGPoint(x: w, y: y))
        }
        ctx.strokePath()

        // 标题水印
        let title = mode == .crazy ? "PEBBLE" : "TURBO"
        let attrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: min(w, h) * 0.16, weight: .black),
            .foregroundColor: UIColor.white.withAlphaComponent(0.10)
        ]
        let ts = title as NSString
        ts.draw(at: CGPoint(x: w * 0.16, y: h * 0.30), withAttributes: attrs)

        // 钉子
        for peg in pegs {
            let px = peg.x * w
            let py = peg.y * h
            let pr = max(2.5, peg.r * w)
            ctx.setFillColor(UIColor.white.withAlphaComponent(0.85).cgColor)
            ctx.beginPath()
            ctx.addArc(center: CGPoint(x: px, y: py), radius: pr,
                       startAngle: 0, endAngle: .pi * 2, clockwise: true)
            ctx.fillPath()
        }

        // 槽位
        for slot in slots {
            let sx = slot.x0 * w
            let sw = (slot.x1 - slot.x0) * w
            let sy = 0.78 * h
            let sh = h - sy
            ctx.setFillColor(slot.color.withAlphaComponent(0.55).cgColor)
            ctx.fill(CGRect(x: sx + 1, y: sy, width: sw - 2, height: sh))
            ctx.setStrokeColor(UIColor.white.withAlphaComponent(0.5).cgColor)
            ctx.setLineWidth(1)
            ctx.stroke(CGRect(x: sx + 1, y: sy, width: sw - 2, height: sh))

            let label = "x\(slot.multiplier)" as NSString
            let la: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: min(sw, sh) * 0.30, weight: .heavy),
                .foregroundColor: UIColor.white
            ]
            let lsize = label.size(withAttributes: la)
            label.draw(at: CGPoint(x: sx + (sw - lsize.width) / 2,
                                   y: sy + (sh - lsize.height) / 2), withAttributes: la)
        }

        // 弹珠
        for ball in balls {
            let bx = ball.x * w
            let by = ball.y * h
            let br = max(5, ball.radius * w)
            ctx.setFillColor(UIColor(red: 0.95, green: 0.20, blue: 0.30, alpha: 1).cgColor)
            ctx.beginPath()
            ctx.addArc(center: CGPoint(x: bx, y: by), radius: br,
                       startAngle: 0, endAngle: .pi * 2, clockwise: true)
            ctx.fillPath()
            // 高光
            ctx.setFillColor(UIColor.white.withAlphaComponent(0.7).cgColor)
            ctx.beginPath()
            ctx.addArc(center: CGPoint(x: bx - br * 0.3, y: by - br * 0.3), radius: br * 0.3,
                       startAngle: 0, endAngle: .pi * 2, clockwise: true)
            ctx.fillPath()
        }
    }
}
