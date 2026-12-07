import Foundation
import SwiftUI

struct GarageView: View {
    @ObservedObject var manager = GameManager.shared
    @Environment(\.dismiss) private var dismiss
    @State private var tab: GarageTab = .skins

    enum GarageTab: Int, CaseIterable {
        case skins, backgrounds, upgrades

        var title: String {
            switch self {
            case .skins: return "弹珠皮肤"
            case .backgrounds: return "动态背景"
            case .upgrades: return "硬件升级"
            }
        }
    }

    var body: some View {
        ZStack {
            AppPalette.background.ignoresSafeArea()
            LinearGradient(colors: [AppPalette.violet.opacity(0.18), .clear],
                           startPoint: .top, endPoint: .center).ignoresSafeArea()

            VStack(spacing: 12) {
                HStack {
                    Button { dismiss() } label: {
                        Image(systemName: "chevron.left")
                            .font(.title3.weight(.bold))
                            .foregroundColor(AppPalette.cyan)
                    }
                    Spacer()
                    Text("车库与升级").font(.system(size: 18, weight: .black, design: .monospaced))
                    Spacer()
                    Text("\(manager.credits) CR")
                        .font(.system(size: 12, weight: .bold, design: .monospaced))
                        .foregroundColor(AppPalette.amber)
                }

                HStack(spacing: 6) {
                    ForEach(GarageTab.allCases, id: \.self) { item in
                        Button { tab = item } label: {
                            Text(item.title)
                                .font(.system(size: 12, weight: .bold, design: .monospaced))
                                .padding(.horizontal, 12).padding(.vertical, 8)
                                .background(tab == item ? AppPalette.violet.opacity(0.28) : Color.white.opacity(0.05))
                                .foregroundColor(tab == item ? AppPalette.text : AppPalette.muted)
                                .cornerRadius(9)
                                .overlay(RoundedRectangle(cornerRadius: 9)
                                    .stroke(tab == item ? AppPalette.violet : Color.clear, lineWidth: 1))
                        }
                        .buttonStyle(.plain)
                    }
                }

                previewPanel
                    .frame(height: 178)

                ScrollView {
                    LazyVStack(spacing: 10) {
                        switch tab {
                        case .skins: skinRows
                        case .backgrounds: backgroundRows
                        case .upgrades: upgradeRows
                        }
                    }
                    .padding(.bottom, 20)
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
        }
    }

    private var previewPanel: some View {
        GlassPanel(accent: tab == .skins ? manager.selectedSkin.primaryColor :
                   tab == .backgrounds ? manager.selectedBackground.tintColor : AppPalette.amber) {
            ZStack {
                switch tab {
                case .skins: skinPreview
                case .backgrounds: backgroundPreview
                case .upgrades: upgradePreview
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .clipShape(RoundedRectangle(cornerRadius: 14))
        }
    }

    private var skinPreview: some View {
        ZStack {
            Circle()
                .fill(RadialGradient(colors: [manager.selectedSkin.primaryColor,
                                              manager.selectedSkin.secondaryColor,
                                              Color.clear],
                                     center: .center, startRadius: 2, endRadius: 60))
                .frame(width: 118, height: 118)
                .shadow(color: manager.selectedSkin.primaryColor, radius: 24)
            Circle()
                .stroke(manager.selectedSkin.primaryColor.opacity(0.7), lineWidth: 2)
                .frame(width: 132, height: 132)
            Text(manager.selectedSkin.englishName)
                .font(.system(size: 10, weight: .bold, design: .monospaced))
                .foregroundColor(AppPalette.text)
                .offset(y: 68)
        }
    }

    @ViewBuilder
    private var backgroundPreview: some View {
        ZStack {
            switch manager.selectedBackground {
            case .nightCity:
                Color(hex: "#040718")
                ForEach(0..<9) { i in
                    Rectangle().fill(AppPalette.cyan.opacity(0.22))
                        .frame(height: 1)
                        .offset(y: CGFloat(i) * 15 - 50)
                }
                ForEach(0..<12) { i in
                    Rectangle().fill(AppPalette.magenta.opacity(0.18))
                        .frame(width: 1)
                        .offset(x: CGFloat(i) * 26 - 140)
                }
            case .dataRain:
                Color(hex: "#030A06")
                HStack(spacing: 10) {
                    ForEach(0..<16) { i in
                        Text(i % 2 == 0 ? "10110" : "00111")
                            .font(.system(size: 9, design: .monospaced))
                            .foregroundColor(AppPalette.lime.opacity(Double(i % 4 + 2) / 6))
                            .rotationEffect(.degrees(90))
                    }
                }
            case .pulsar:
                Color(hex: "#0B0320")
                ForEach(0..<5) { i in
                    Circle().stroke(AppPalette.violet.opacity(0.55 - Double(i) * 0.08), lineWidth: 1.4)
                        .frame(width: CGFloat(36 + i * 28), height: CGFloat(36 + i * 28))
                }
                Circle().fill(AppPalette.magenta.opacity(0.6)).frame(width: 16, height: 16)
                    .shadow(color: AppPalette.magenta, radius: 18)
            }
            Text(manager.selectedBackground.englishName)
                .font(.system(size: 10, weight: .bold, design: .monospaced))
                .foregroundColor(AppPalette.text)
                .offset(y: 68)
        }
    }

    private var upgradePreview: some View {
        VStack(spacing: 10) {
            HStack {
                ForEach(UpgradeKind.allCases) { kind in
                    let level = manager.level(for: kind)
                    VStack(spacing: 4) {
                        Image(systemName: kind.symbol)
                            .font(.title2)
                            .foregroundColor(level > 0 ? AppPalette.amber : AppPalette.muted)
                        HStack(spacing: 3) {
                            ForEach(0..<3) { i in
                                Capsule().fill(i < level ? AppPalette.amber : Color.white.opacity(0.15))
                                    .frame(width: 12, height: 4)
                            }
                        }
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            Text("SHIELD \(UpgradeKind.shieldDuration.displayValue(level: manager.level(for: .shieldDuration)))   ·   " +
                 "CAP \(UpgradeKind.overdriveEfficiency.displayValue(level: manager.level(for: .overdriveEfficiency)))   ·   " +
                 "CR \(UpgradeKind.creditBonus.displayValue(level: manager.level(for: .creditBonus)))")
                .font(.system(size: 9, design: .monospaced))
                .foregroundColor(AppPalette.muted)
        }
    }

    private var skinRows: some View {
        ForEach(BallSkin.allCases) { skin in
            let owned = manager.unlockedSkins.contains(skin)
            let selected = manager.selectedSkin == skin
            GarageRow(title: skin.name, subtitle: skin.effectDescription,
                      detail: skin.englishName, accent: skin.primaryColor,
                      actionTitle: selected ? "已装备" : owned ? "装备" : "\(skin.unlockCost) CR",
                      disabled: selected) {
                manager.purchaseSkin(skin)
            }
        }
    }

    private var backgroundRows: some View {
        ForEach(BackgroundTheme.allCases) { theme in
            let owned = manager.unlockedBackgrounds.contains(theme)
            let selected = manager.selectedBackground == theme
            GarageRow(title: theme.name, subtitle: theme.description,
                      detail: theme.englishName, accent: theme.tintColor,
                      actionTitle: selected ? "使用中" : owned ? "启用" : "\(theme.unlockCost) CR",
                      disabled: selected) {
                manager.purchaseBackground(theme)
            }
        }
    }

    private var upgradeRows: some View {
        ForEach(UpgradeKind.allCases) { kind in
            let level = manager.level(for: kind)
            let price = manager.cost(for: kind)
            GarageRow(title: kind.title, subtitle: kind.detail,
                      detail: "LV \(level)/3 · \(kind.displayValue(level: level))",
                      accent: AppPalette.amber,
                      actionTitle: level >= 3 ? "MAX" : "\(price ?? 0) CR",
                      disabled: level >= 3) {
                manager.purchaseUpgrade(kind)
            }
        }
    }
}

private struct GarageRow: View {
    let title: String
    let subtitle: String
    let detail: String
    let accent: Color
    let actionTitle: String
    let disabled: Bool
    let action: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            RoundedRectangle(cornerRadius: 8)
                .fill(accent.opacity(0.18))
                .overlay(RoundedRectangle(cornerRadius: 8).stroke(accent.opacity(0.6)))
                .frame(width: 40, height: 40)
                .overlay(Image(systemName: "sparkles").foregroundColor(accent).font(.caption))
            VStack(alignment: .leading, spacing: 3) {
                HStack {
                    Text(title).font(.system(size: 13, weight: .bold, design: .monospaced))
                    Text(detail).font(.system(size: 9, design: .monospaced)).foregroundColor(accent)
                }
                Text(subtitle).font(.system(size: 10, design: .monospaced)).foregroundColor(AppPalette.muted)
                    .lineLimit(2)
            }
            Spacer()
            Button(action: action) {
                Text(actionTitle)
                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                    .padding(.horizontal, 9).padding(.vertical, 6)
                    .background(disabled ? Color.white.opacity(0.06) : accent.opacity(0.18))
                    .foregroundColor(disabled ? AppPalette.muted : accent)
                    .cornerRadius(7)
                    .overlay(RoundedRectangle(cornerRadius: 7)
                        .stroke(accent.opacity(disabled ? 0.15 : 0.6), lineWidth: 1))
            }
            .buttonStyle(.plain)
            .disabled(disabled)
        }
        .padding(12)
        .background(RoundedRectangle(cornerRadius: 12).fill(Color.white.opacity(0.045)))
    }
}
