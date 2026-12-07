import Foundation
import SwiftUI

struct AchievementsView: View {
    @ObservedObject var manager = GameManager.shared
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            AppPalette.background.ignoresSafeArea()
            LinearGradient(colors: [AppPalette.amber.opacity(0.13), .clear],
                           startPoint: .top, endPoint: .center).ignoresSafeArea()

            VStack(spacing: 14) {
                HStack {
                    Button { dismiss() } label: {
                        Image(systemName: "chevron.left")
                            .font(.title3.weight(.bold))
                            .foregroundColor(AppPalette.cyan)
                    }
                    Spacer()
                    Text("任务成就").font(.system(size: 18, weight: .black, design: .monospaced))
                    Spacer()
                    Text("\(manager.credits) CR")
                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                        .foregroundColor(AppPalette.amber)
                }

                Text("已达成 \(manager.unlockedAchievements.count)/\(Achievement.all.count) · 待领取 \(manager.unlockedAchievements.count - manager.claimedAchievements.count)")
                    .font(.system(size: 10, design: .monospaced))
                    .foregroundColor(AppPalette.muted)

                ScrollView {
                    LazyVStack(spacing: 10) {
                        ForEach(Achievement.all) { achievement in
                            let unlocked = manager.unlockedAchievements.contains(achievement.id)
                            let claimed = manager.claimedAchievements.contains(achievement.id)
                            GlassPanel(accent: unlocked && !claimed ? AppPalette.amber :
                                       unlocked ? AppPalette.lime : AppPalette.muted, cornerRadius: 14) {
                                HStack(spacing: 12) {
                                    Image(systemName: achievement.symbol)
                                        .font(.title2)
                                        .foregroundColor(unlocked ? AppPalette.amber : AppPalette.muted)
                                        .frame(width: 32)
                                    VStack(alignment: .leading, spacing: 3) {
                                        Text(achievement.title)
                                            .font(.system(size: 13, weight: .bold, design: .monospaced))
                                            .foregroundColor(unlocked ? AppPalette.text : AppPalette.muted)
                                        Text(achievement.detail)
                                            .font(.system(size: 10, design: .monospaced))
                                            .foregroundColor(AppPalette.muted)
                                    }
                                    Spacer()
                                    Button {
                                        if manager.claimAchievement(achievement.id) {
                                            SynthSoundManager.shared.play(.achievement)
                                        }
                                    } label: {
                                        Text(claimed ? "已领取" : unlocked ? "+\(achievement.reward) CR" : "未达成")
                                            .font(.system(size: 10, weight: .bold, design: .monospaced))
                                            .padding(.horizontal, 10).padding(.vertical, 7)
                                            .background(claimed ? Color.white.opacity(0.06) :
                                                        unlocked ? AppPalette.amber.opacity(0.18) : Color.clear)
                                            .foregroundColor(claimed ? AppPalette.muted :
                                                             unlocked ? AppPalette.amber : AppPalette.muted)
                                            .cornerRadius(8)
                                            .overlay(RoundedRectangle(cornerRadius: 8)
                                                .stroke(unlocked && !claimed ? AppPalette.amber.opacity(0.6) : Color.clear))
                                    }
                                    .buttonStyle(.plain)
                                    .disabled(!unlocked || claimed)
                                }
                            }
                        }
                    }
                    .padding(.bottom, 20)
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 10)
        }
    }
}
