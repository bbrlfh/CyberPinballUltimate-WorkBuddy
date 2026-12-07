import Foundation
import SwiftUI

struct GameOverView: View {
    @ObservedObject var state: GameState
    let mode: GameMode
    let onRestart: () -> Void
    let onMenu: () -> Void

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(hex: "#120620"), AppPalette.background, Color(hex: "#04121E")],
                           startPoint: .top, endPoint: .bottom).ignoresSafeArea()
            RadialGradient(colors: [AppPalette.magenta.opacity(0.20), .clear],
                           center: .top, startRadius: 10, endRadius: 420).ignoresSafeArea()

            VStack(spacing: 18) {
                Spacer()
                GlitchTitle("GAME OVER", size: 36)
                Text(mode.englishTitle + " · " + mode.title)
                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                    .foregroundColor(mode.accentColor)

                GlassPanel(accent: AppPalette.cyan) {
                    VStack(spacing: 14) {
                        resultRow(title: "本局得分", value: String(format: "%06d", state.score), accent: AppPalette.text)
                        Divider().background(AppPalette.cyan.opacity(0.25))
                        resultRow(title: "历史最高", value: String(format: "%06d", state.finalBest), accent: AppPalette.amber)
                        if state.isNewBest {
                            Text("NEW HIGH SCORE")
                                .font(.system(size: 10, weight: .black, design: .monospaced))
                                .foregroundColor(AppPalette.lime)
                                .shadow(color: AppPalette.lime, radius: 8)
                        }
                        Divider().background(AppPalette.cyan.opacity(0.25))
                        resultRow(title: "最高连击", value: "x\(state.maxCombo)", accent: AppPalette.magenta)
                        resultRow(title: "赚取点数", value: "+\(state.finalCredits) CR", accent: AppPalette.lime)
                        if mode == .bossRaid {
                            resultRow(title: "抵达阶段", value: "PHASE \(state.bossPhase)", accent: AppPalette.violet)
                        }
                    }
                }

                NeonButton(title: "再来一局", symbol: "arrow.clockwise", accent: AppPalette.cyan, action: onRestart)
                NeonButton(title: "返回主菜单", symbol: "house.fill", accent: AppPalette.violet, action: onMenu)
                Spacer()
            }
            .padding(.horizontal, 20)
        }
        .onAppear { SynthSoundManager.shared.play(.achievement, volume: 0.4) }
    }

    private func resultRow(title: String, value: String, accent: Color) -> some View {
        HStack {
            Text(title)
                .font(.system(size: 11, design: .monospaced))
                .foregroundColor(AppPalette.muted)
            Spacer()
            Text(value)
                .font(.system(size: 16, weight: .black, design: .monospaced))
                .foregroundColor(accent)
        }
    }
}
