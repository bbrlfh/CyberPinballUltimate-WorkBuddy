import Foundation
import SwiftUI

// 故障风霓虹标题
struct GlitchTitle: View {
    let text: String
    var size: CGFloat = 34
    var color: Color = .white

    var body: some View {
        ZStack {
            Text(text)
                .font(.system(size: size, weight: .black, design: .monospaced))
                .foregroundColor(color.opacity(0.55))
                .offset(x: -2, y: 1)
            Text(text)
                .font(.system(size: size, weight: .black, design: .monospaced))
                .foregroundColor(AppColors.cyan.opacity(0.55))
                .offset(x: 2, y: -1)
            Text(text)
                .font(.system(size: size, weight: .black, design: .monospaced))
                .foregroundColor(color)
        }
    }
}

// 霓虹按钮
struct NeonButton: View {
    let title: String
    var symbol: String? = nil
    var accent: Color = AppColors.cyan
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let symbol { Image(systemName: symbol) }
                Text(title)
                    .font(.system(size: 15, weight: .black, design: .monospaced))
            }
            .foregroundColor(.white)
            .padding(.horizontal, 22)
            .padding(.vertical, 13)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(accent.opacity(0.22))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(accent, lineWidth: 1.5)
            )
            .shadow(color: accent.opacity(0.45), radius: 10)
        }
        .buttonStyle(.plain)
    }
}

// 数据胶囊
struct StatChip: View {
    let title: String
    let value: String
    var accent: Color = AppColors.cyan

    var body: some View {
        VStack(spacing: 2) {
            Text(title)
                .font(.system(size: 8, weight: .bold, design: .monospaced))
                .foregroundColor(AppColors.muted)
            Text(value)
                .font(.system(size: 15, weight: .black, design: .monospaced))
                .foregroundColor(accent)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(Color.white.opacity(0.06))
        .cornerRadius(10)
    }
}

// 霓虹进度条
struct NeonProgress: View {
    let value: Double
    var accent: Color = AppColors.cyan
    var height: CGFloat = 7

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(Color.white.opacity(0.10))
                Capsule()
                    .fill(accent)
                    .frame(width: geo.size.width * CGFloat(max(0, min(1, value))))
                    .shadow(color: accent.opacity(0.6), radius: 6)
            }
        }
        .frame(height: height)
    }
}

// 金币胶囊
struct CoinPill: View {
    let value: Int
    var compact: Bool = false

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: "yensign.circle.fill")
                .foregroundColor(AppColors.goldDark)
            Text("\(value)")
                .font(.system(size: compact ? 13 : 15, weight: .black, design: .monospaced))
                .foregroundColor(.white)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(Color.black.opacity(0.28))
        .cornerRadius(16)
    }
}
