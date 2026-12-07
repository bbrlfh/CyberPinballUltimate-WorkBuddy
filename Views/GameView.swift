import Foundation
import SpriteKit
import SwiftUI

struct GameView: View {
    @ObservedObject var manager = GameManager.shared
    @ObservedObject var state: GameState
    let mode: GameMode
    let onFinish: () -> Void

    @State private var scene: CyberPinballScene?
    @State private var charging = false

    var body: some View {
        ZStack {
            AppPalette.background.ignoresSafeArea()

            if let scene {
                SpriteKitContainer(scene: scene, paused: state.isPaused)
                    .ignoresSafeArea()
            }

            VStack(spacing: 0) {
                hud
                Spacer()
            }

            HStack {
                Spacer()
                chargePad
                    .padding(.trailing, 8)
            }

            if let banner = state.banner {
                Text(banner.text)
                    .font(.system(size: banner.size, weight: .black, design: .monospaced))
                    .foregroundColor(Color(hex: banner.color))
                    .shadow(color: Color(hex: banner.color), radius: 18)
                    .transition(.scale.combined(with: .opacity))
                    .animation(.spring(response: 0.28, dampingFraction: 0.7), value: banner.id)
                    .allowsHitTesting(false)
                    .offset(y: -60)
            }

            if let toast = state.toast {
                VStack {
                    Spacer()
                    Text(toast)
                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                        .foregroundColor(AppPalette.amber)
                        .padding(.horizontal, 14).padding(.vertical, 8)
                        .background(RoundedRectangle(cornerRadius: 8).fill(Color.black.opacity(0.75)))
                        .overlay(RoundedRectangle(cornerRadius: 8).stroke(AppPalette.amber.opacity(0.5)))
                        .padding(.bottom, 26)
                }
                .allowsHitTesting(false)
            }

            if state.isPaused {
                pauseOverlay
            }
        }
        .onAppear {
            if scene == nil {
                let created = CyberPinballScene(mode: mode, state: state, manager: manager)
                created.state = state
                scene = created
            }
            SynthSoundManager.shared.setEnabled(manager.soundEnabled)
        }
        .onChange(of: state.isGameOver) { newValue in
            if newValue { onFinish() }
        }
    }

    private var hud: some View {
        VStack(spacing: 8) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("SCORE")
                        .font(.system(size: 9, weight: .bold, design: .monospaced))
                        .foregroundColor(AppPalette.muted)
                    Text(String(format: "%06d", state.score))
                        .font(.system(size: 26, weight: .black, design: .monospaced))
                        .foregroundColor(AppPalette.text)
                        .shadow(color: AppPalette.cyan.opacity(0.6), radius: 8)
                }
                Spacer()
                StatChip(title: "MULTIPLIER", value: "x\(state.multiplier)", accent: AppPalette.amber)
                StatChip(title: "COMBO", value: "\(state.combo)", accent: AppPalette.magenta)
                Button {
                    state.isPaused.toggle()
                    SynthSoundManager.shared.play(.uiClick)
                } label: {
                    Image(systemName: state.isPaused ? "play.fill" : "pause.fill")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(AppPalette.cyan)
                        .frame(width: 34, height: 34)
                        .background(Color.white.opacity(0.07))
                        .cornerRadius(9)
                        .overlay(RoundedRectangle(cornerRadius: 9).stroke(AppPalette.cyan.opacity(0.45)))
                }
                .buttonStyle(.plain)
            }

            modeStatus

            HStack(spacing: 6) {
                Text("OVERDRIVE")
                    .font(.system(size: 9, weight: .bold, design: .monospaced))
                    .foregroundColor(state.isOverdrive ? AppPalette.magenta : AppPalette.muted)
                NeonProgress(value: state.overdriveProgress,
                             accent: state.isOverdrive ? AppPalette.magenta : AppPalette.cyan,
                             height: 7)
                Text(state.isOverdrive ? String(format: "%.0fs", state.overdriveRemaining) :
                     "\(Int(state.overdriveProgress * 100))%")
                    .font(.system(size: 9, weight: .bold, design: .monospaced))
                    .foregroundColor(AppPalette.text)
                    .frame(width: 38, alignment: .trailing)
            }

            if state.isTilted {
                Text("TILT LOCK · 挡板已锁定")
                    .font(.system(size: 11, weight: .black, design: .monospaced))
                    .foregroundColor(AppPalette.red)
            }
        }
        .padding(12)
        .background(
            Rectangle()
                .fill(.ultraThinMaterial)
                .overlay(Color.black.opacity(0.18))
        )
        .overlay(Rectangle().frame(height: 1, alignment: .bottom)
            .foregroundColor(AppPalette.cyan.opacity(0.35)), alignment: .bottom)
    }

    @ViewBuilder
    private var modeStatus: some View {
        switch mode {
        case .classic:
            HStack {
                Text("BALLS")
                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                    .foregroundColor(AppPalette.muted)
                ForEach(0..<3) { index in
                    Circle()
                        .fill(index < state.ballsRemaining ? AppPalette.cyan : Color.white.opacity(0.12))
                        .frame(width: 10, height: 10)
                        .shadow(color: index < state.ballsRemaining ? AppPalette.cyan : .clear, radius: 5)
                }
                Spacer()
                Text(state.shieldRemaining > 0 ?
                     "SHIELD \(Int(ceil(state.shieldRemaining)))s" :
                     (state.kickbackReady ? "KICKBACK READY" : "KICKBACK CHARGING"))
                    .font(.system(size: 9, weight: .bold, design: .monospaced))
                    .foregroundColor(state.shieldRemaining > 0 ? AppPalette.lime : AppPalette.muted)
            }
        case .timeAttack:
            HStack {
                Text("TIME \(state.timeRemaining)s")
                    .font(.system(size: 14, weight: .black, design: .monospaced))
                    .foregroundColor(state.timeRemaining <= 15 ? AppPalette.red : AppPalette.magenta)
                Spacer()
                Text("无限球 · 掉球 -5s · 连击归零")
                    .font(.system(size: 9, design: .monospaced))
                    .foregroundColor(AppPalette.muted)
            }
        case .bossRaid:
            VStack(spacing: 4) {
                HStack {
                    Text("AI BOSS · PHASE \(state.bossPhase)")
                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                        .foregroundColor(AppPalette.violet)
                    Spacer()
                    Text("HP \(state.bossHP)/\(state.bossMaxHP)")
                        .font(.system(size: 9, weight: .bold, design: .monospaced))
                        .foregroundColor(AppPalette.red)
                }
                NeonProgress(value: Double(state.bossHP) / Double(max(1, state.bossMaxHP)),
                             accent: AppPalette.red, height: 7)
                NeonProgress(value: Double(state.bossShield) / Double(max(1, state.bossMaxShield)),
                             accent: AppPalette.cyan, height: 5)
            }
        }
    }

    private var chargePad: some View {
        VStack(spacing: 6) {
            Text("LAUNCH")
                .font(.system(size: 8, weight: .bold, design: .monospaced))
                .foregroundColor(AppPalette.amber)
            ZStack(alignment: .bottom) {
                RoundedRectangle(cornerRadius: 22)
                    .fill(Color.black.opacity(0.55))
                RoundedRectangle(cornerRadius: 22)
                    .fill(LinearGradient(colors: [AppPalette.amber, AppPalette.magenta],
                                         startPoint: .bottom, endPoint: .top))
                    .frame(height: 164 * CGFloat(state.charge))
                    .opacity(0.75)
                RoundedRectangle(cornerRadius: 22)
                    .stroke(AppPalette.amber.opacity(0.6), lineWidth: 1.2)
                    .shadow(color: AppPalette.amber.opacity(0.5), radius: charging ? 12 : 4)
            }
            .frame(width: 44, height: 164)
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { _ in
                        if !charging {
                            charging = true
                            scene?.beginCharge()
                            SynthSoundManager.shared.play(.uiClick, pitch: 1.2, volume: 0.3)
                        }
                    }
                    .onEnded { _ in
                        charging = false
                        scene?.releaseCharge()
                    }
            )
            Text("HOLD")
                .font(.system(size: 8, weight: .bold, design: .monospaced))
                .foregroundColor(AppPalette.muted)
        }
    }

    private var pauseOverlay: some View {
        ZStack {
            Color.black.opacity(0.72).ignoresSafeArea()
            VStack(spacing: 18) {
                GlitchTitle("PAUSED", size: 34)
                NeonButton(title: "继续游戏", symbol: "play.fill", accent: AppPalette.cyan) {
                    state.isPaused = false
                }
                Text("左右半屏下方控制挡板 · 中上部轻触晃台 · 右侧蓄力发球")
                    .font(.system(size: 10, design: .monospaced))
                    .foregroundColor(AppPalette.muted)
                    .multilineTextAlignment(.center)
            }
        }
    }
}

private struct SpriteKitContainer: UIViewRepresentable {
    let scene: CyberPinballScene
    let paused: Bool

    func makeUIView(context: Context) -> PinballSKView {
        let view = PinballSKView(frame: .zero)
        view.backgroundColor = .black
        view.ignoresSiblingOrder = true
        view.showsFPS = false
        view.showsNodeCount = false
        view.pinballScene = scene
        return view
    }

    func updateUIView(_ uiView: PinballSKView, context: Context) {
        scene.isPaused = paused
    }

    static func dismantleUIView(_ uiView: PinballSKView, coordinator: ()) {
        uiView.presentScene(nil)
    }
}

/// 自定义 SKView：SwiftUI 首次布局时 view 的 bounds 可能是 .zero，
/// 若此时就 presentScene，aspectFit 会算出错位缩放（台面被放大裁到左下角）。
/// 改为在 layoutSubviews 拿到真实尺寸后再 present，并在尺寸变化时同步。
private final class PinballSKView: SKView {
    weak var pinballScene: CyberPinballScene?
    private var didPresent = false

    override func layoutSubviews() {
        super.layoutSubviews()
        guard bounds.width > 0, bounds.height > 0, let scene = pinballScene else { return }

        if !didPresent {
            scene.size = TableLayout.size
            scene.scaleMode = .aspectFit
            presentScene(scene)
            didPresent = true
        }
    }
}
