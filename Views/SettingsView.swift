import Foundation
import SwiftUI

struct SettingsView: View {
    @ObservedObject var manager = GameManager.shared
    @Environment(\.dismiss) private var dismiss
    @State private var crashReport = CrashDiagnostics.lastReport

    var body: some View {
        ZStack {
            AppPalette.background.ignoresSafeArea()
            LinearGradient(colors: [AppPalette.cyan.opacity(0.12), .clear],
                           startPoint: .top, endPoint: .center).ignoresSafeArea()

            VStack(spacing: 16) {
                HStack {
                    Button { dismiss() } label: {
                        Image(systemName: "chevron.left")
                            .font(.title3.weight(.bold))
                            .foregroundColor(AppPalette.cyan)
                    }
                    Spacer()
                    Text("设置").font(.system(size: 18, weight: .black, design: .monospaced))
                    Spacer()
                    Color.clear.frame(width: 24)
                }

                GlassPanel(accent: AppPalette.cyan) {
                    VStack(spacing: 4) {
                        ToggleRow(title: "程序化电子音效",
                                  subtitle: "AVAudioEngine 实时合成，无音频文件",
                                  symbol: "speaker.wave.2.fill",
                                  isOn: Binding(get: { manager.soundEnabled },
                                                set: { manager.setSound($0) }))
                        Divider().background(Color.white.opacity(0.08))
                        ToggleRow(title: "触感震动",
                                  subtitle: "挡板、Boss 受击、Tilt 警告",
                                  symbol: "iphone.radiowaves.left.and.right",
                                  isOn: Binding(get: { manager.hapticsEnabled },
                                                set: { manager.setHaptics($0) }))
                        Divider().background(Color.white.opacity(0.08))
                        ToggleRow(title: "真机晃台",
                                  subtitle: "CoreMotion 检测横向轻晃，连续 3 次 TILT",
                                  symbol: "gyroscope",
                                  isOn: Binding(get: { manager.nudgeEnabled },
                                                set: { manager.setNudge($0) }))
                    }
                }

                GlassPanel(accent: AppPalette.violet) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("操作说明")
                            .font(.system(size: 12, weight: .bold, design: .monospaced))
                            .foregroundColor(AppPalette.violet)
                        Text("左下 / 右下屏幕：左右挡板（支持多点触控）\n右侧 LAUNCH 蓄力条：按住蓄力，松开发球\n屏幕中上部左右轻触：晃台救球（3 次 TILT）\n顶部 C / Y / B 全亮：基础倍率 +1（上限 x5）\n过载 100%：自动 CYBER OVERDRIVE 双球 + 双倍得分")
                            .font(.system(size: 10, design: .monospaced))
                            .foregroundColor(AppPalette.muted)
                            .lineSpacing(5)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }

                if let crashReport, !crashReport.isEmpty {
                    GlassPanel(accent: AppPalette.red) {
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text("上次崩溃记录（侧载排障用）")
                                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                                    .foregroundColor(AppPalette.red)
                                Spacer()
                                Button("清除") {
                                    CrashDiagnostics.clear()
                                    self.crashReport = nil
                                }
                                .font(.system(size: 10, design: .monospaced))
                                .foregroundColor(AppPalette.muted)
                            }
                            ScrollView {
                                Text(crashReport)
                                    .font(.system(size: 9, design: .monospaced))
                                    .foregroundColor(AppPalette.text)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }
                            .frame(maxHeight: 110)
                        }
                    }
                }

                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.top, 10)
        }
        .onAppear { crashReport = CrashDiagnostics.lastReport }
    }
}

private struct ToggleRow: View {
    let title: String
    let subtitle: String
    let symbol: String
    @Binding var isOn: Bool

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: symbol)
                .font(.title3)
                .foregroundColor(isOn ? AppPalette.cyan : AppPalette.muted)
                .frame(width: 28)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 12, weight: .bold, design: .monospaced))
                    .foregroundColor(AppPalette.text)
                Text(subtitle)
                    .font(.system(size: 9, design: .monospaced))
                    .foregroundColor(AppPalette.muted)
            }
            Spacer()
            Toggle("", isOn: $isOn)
                .labelsHidden()
                .tint(AppPalette.cyan)
        }
        .padding(.vertical, 8)
    }
}
