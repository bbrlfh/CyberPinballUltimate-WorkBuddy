import Foundation
import SwiftUI

enum BallSkin: String, CaseIterable, Identifiable, Codable {
    case electricCore
    case plasma
    case matrixGlitch
    case solarGold
    case voidPhantom

    var id: String { rawValue }

    var name: String {
        switch self {
        case .electricCore: return "电光核心"
        case .plasma: return "等离子体"
        case .matrixGlitch: return "矩阵故障"
        case .solarGold: return "烈日流金"
        case .voidPhantom: return "虚空幻影"
        }
    }

    var englishName: String {
        switch self {
        case .electricCore: return "ELECTRIC CORE"
        case .plasma: return "PLASMA"
        case .matrixGlitch: return "MATRIX GLITCH"
        case .solarGold: return "SOLAR GOLD"
        case .voidPhantom: return "VOID PHANTOM"
        }
    }

    var effectDescription: String {
        switch self {
        case .electricCore: return "青色光带 · 稳定电弧拖尾"
        case .plasma: return "洋红电火花 · 高频闪烁尾迹"
        case .matrixGlitch: return "荧光绿像素块 · 数字残影"
        case .solarGold: return "金色星尘 · 缓慢扩散光晕"
        case .voidPhantom: return "深紫残影 · 长拖尾低亮度"
        }
    }

    var unlockCost: Int {
        switch self {
        case .electricCore: return 0
        case .plasma: return 1200
        case .matrixGlitch: return 2400
        case .solarGold: return 4200
        case .voidPhantom: return 6800
        }
    }

    var primaryHex: String {
        switch self {
        case .electricCore: return "#19E7FF"
        case .plasma: return "#FF2BB8"
        case .matrixGlitch: return "#6BFF4D"
        case .solarGold: return "#FFC23D"
        case .voidPhantom: return "#9A5CFF"
        }
    }

    var secondaryHex: String {
        switch self {
        case .electricCore: return "#FFFFFF"
        case .plasma: return "#FFE14D"
        case .matrixGlitch: return "#0B6B3A"
        case .solarGold: return "#FF6B2C"
        case .voidPhantom: return "#2B0B5A"
        }
    }

    /// 尾迹参数：长度、出生率、速度、是否方形粒子。
    var trail: (lifetime: CGFloat, birthRate: CGFloat, speed: CGFloat, pixel: Bool) {
        switch self {
        case .electricCore: return (0.34, 46, 22, false)
        case .plasma: return (0.26, 70, 46, false)
        case .matrixGlitch: return (0.42, 40, 16, true)
        case .solarGold: return (0.70, 30, 10, false)
        case .voidPhantom: return (0.95, 34, 8, false)
        }
    }

    var primaryColor: Color { Color(hex: primaryHex) }
    var secondaryColor: Color { Color(hex: secondaryHex) }
}
