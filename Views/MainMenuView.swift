import Foundation
import SwiftUI

struct MainMenuView: View {
    @ObservedObject var manager = GameManager.shared
    @Binding var selectedMode: GameMode

    let onStart: () -> Void
    let onGarage: () -> Void
    let onAchievements: () -> Void
    let onSettings: () -> Void

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(hex: "#080A1C"), AppPalette.background, Color(hex: "#160A26")],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
                .ignoresSafeArea()

            RadialGradient(colors: [AppPalette.magenta.opacity(0.16), .clear],
                           center: .topTrailing, startRadius: 20, endRadius: 420)
                .ignoresSafeArea()

            VStack(spacing: 14) {
                Spacer(minLength: 8)

                GlitchTitle("CYBER PINBALL", size: 34)
                Text("U L T I M A T E   /   赛博朋克霓虹弹珠")
                    .font(.system(size: 11, weight: .semibold, design: .monospaced))
                    .foregroundColor(AppPalette.cyan.opacity(0.85))

                HStack(spacing: 16) {
                    Label("\(manager.credits) CR", systemImage: "bolt.fill")
                    Label("\(manager.unlockedAchievements.count - manager.claimedAchievements.count) 待领", systemImage: "checkmark.seal")
                }
                .font(.system(size: 11, weight: .bold, design: .monospaced))
                .foregroundColor(AppPalette.amber)
                .padding(.top, 2)

                TabView(selection: $selectedMode) {
                    ForEach(GameMode.allCases) { mode in
                        modeCard(mode)
                            .tag(mode)
                            .padding(.horizontal, 6)
                    }
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
                .frame(height: 196)

                HStack(spacing: 6) {
                    ForEach(GameMode.allCases) { mode in
                        Capsule()
                            .fill(mode == selectedMode ? mode.accentColor : Color.white.opacity(0.18))
                            .frame(width: mode == selectedMode ? 22 : 7, height: 5)
                            .animation(.easeInOut, value: selectedMode)
                    }
                }

                NeonButton(title: "开始游戏", subtitle: selectedMode.tagline,
                           symbol: "play.fill", accent: selectedMode.accentColor, action: onStart)

                HStack(spacing: 10) {
                    NeonButton(title: "车库", symbol: "paintbrush.fill", accent: AppPalette.violet, action: onGarage)
                    NeonButton(title: "任务", symbol: "trophy.fill", accent: AppPalette.amber, action: onAchievements)
                    NeonButton(title: "设置", symbol: "gearshape.fill", accent: AppPalette.cyan, action: onSettings)
                }

                Spacer(minLength: 4)
            }
            .padding(.horizontal, 18)
        }
    }

    @ViewBuilder
    private func modeCard(_ mode: GameMode) -> some View {
        let active = mode == selectedMode
        GlassPanel(accent: mode.accentColor, cornerRadius: 22) {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: mode.symbol)
                        .font(.title2)
                        .foregroundColor(mode.accentColor)
                    Spacer()
                    Text(mode.englishTitle)
                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                        .foregroundColor(mode.accentColor.opacity(0.7))
                }
                Text(mode.title)
                    .font(.system(size: 25, weight: .black, design: .monospaced))
                    .foregroundColor(AppPalette.text)
                Text(mode.tagline)
                    .font(.system(size: 11, design: .monospaced))
                    .foregroundColor(mode.accentColor.opacity(0.9))
                Text(mode.detail)
                    .font(.system(size: 11, design: .monospaced))
                    .foregroundColor(AppPalette.muted)
                    .lineLimit(3)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, minHeight: 164, alignment: .leading)
            .opacity(active ? 1 : 0.55)
            .scaleEffect(active ? 1 : 0.96)
        }
    }
}
