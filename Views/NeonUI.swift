import Foundation
import SwiftUI

extension Color {
    init(hex: String) {
        self.init(UIColor(hex: hex))
    }
}

enum AppPalette {
    static let background = Color(hex: "#05060F")
    static let cyan = Color(hex: "#19E7FF")
    static let magenta = Color(hex: "#FF2BB8")
    static let lime = Color(hex: "#6BFF4D")
    static let amber = Color(hex: "#FFC23D")
    static let violet = Color(hex: "#B14CFF")
    static let red = Color(hex: "#FF3B48")
    static let text = Color(hex: "#E7F6FF")
    static let muted = Color(hex: "#7C8DA8")
}

struct GlassPanel<Content: View>: View {
    let accent: Color
    let cornerRadius: CGFloat
    let content: Content

    init(accent: Color = AppPalette.cyan, cornerRadius: CGFloat = 18,
         @ViewBuilder content: () -> Content) {
        self.accent = accent
        self.cornerRadius = cornerRadius
        self.content = content()
    }

    var body: some View {
        content
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(Color.white.opacity(0.055))
                    .background(.ultraThinMaterial)
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(accent.opacity(0.38), lineWidth: 1.2)
            )
            .shadow(color: accent.opacity(0.16), radius: 14)
    }
}

struct NeonButton: View {
    let title: String
    let subtitle: String?
    let symbol: String?
    let accent: Color
    let action: () -> Void

    init(title: String, subtitle: String? = nil, symbol: String? = nil,
         accent: Color = AppPalette.cyan, action: @escaping () -> Void) {
        self.title = title
        self.subtitle = subtitle
        self.symbol = symbol
        self.accent = accent
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                if let symbol {
                    Image(systemName: symbol)
                        .font(.title3.weight(.semibold))
                        .frame(width: 26)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.system(.headline, design: .monospaced))
                        .foregroundColor(AppPalette.text)
                    if let subtitle {
                        Text(subtitle)
                            .font(.system(.caption, design: .monospaced))
                            .foregroundColor(AppPalette.muted)
                    }
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption.weight(.bold))
                    .foregroundColor(accent)
            }
            .padding(.vertical, 12)
            .padding(.horizontal, 14)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(accent.opacity(0.10))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(accent.opacity(0.55), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
}

struct GlitchTitle: View {
    let text: String
    let size: CGFloat
    @State private var phase: CGFloat = 0

    init(_ text: String, size: CGFloat = 42) {
        self.text = text
        self.size = size
    }

    var body: some View {
        ZStack {
            Text(text)
                .font(.system(size: size, weight: .black, design: .monospaced))
                .foregroundColor(AppPalette.magenta)
                .offset(x: -2 + phase, y: 1)
                .opacity(0.75)
            Text(text)
                .font(.system(size: size, weight: .black, design: .monospaced))
                .foregroundColor(AppPalette.cyan)
                .offset(x: 2 - phase, y: -1)
                .opacity(0.75)
            Text(text)
                .font(.system(size: size, weight: .black, design: .monospaced))
                .foregroundColor(AppPalette.text)
                .shadow(color: AppPalette.cyan.opacity(0.9), radius: 12)
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 0.16).repeatForever(autoreverses: true)) {
                phase = 3
            }
        }
    }
}

struct NeonProgress: View {
    let value: Double
    let accent: Color
    let height: CGFloat

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Color.white.opacity(0.10))
                Capsule()
                    .fill(LinearGradient(colors: [accent.opacity(0.55), accent],
                                         startPoint: .leading, endPoint: .trailing))
                    .frame(width: geo.size.width * CGFloat(min(1, max(0, value))))
                    .shadow(color: accent, radius: 8)
            }
            .frame(height: height)
        }
        .frame(height: height)
    }
}

struct StatChip: View {
    let title: String
    let value: String
    let accent: Color

    var body: some View {
        VStack(spacing: 2) {
            Text(title)
                .font(.system(size: 9, weight: .bold, design: .monospaced))
                .foregroundColor(AppPalette.muted)
            Text(value)
                .font(.system(size: 17, weight: .bold, design: .monospaced))
                .foregroundColor(accent)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .frame(minWidth: 62)
    }
}
