import Foundation
import SwiftUI

enum GameMode: String, CaseIterable, Identifiable, Codable {
    case classic
    case timeAttack
    case bossRaid

    var id: String { rawValue }

    var title: String {
        switch self {
        case .classic: return "经典模式"
        case .timeAttack: return "限时狂飙"
        case .bossRaid: return "BOSS 攻坚战"
        }
    }

    var englishTitle: String {
        switch self {
        case .classic: return "CLASSIC"
        case .timeAttack: return "TIME ATTACK"
        case .bossRaid: return "BOSS RAID"
        }
    }

    var tagline: String {
        switch self {
        case .classic: return "3 颗球 · 任务挑战 · 传统计分"
        case .timeAttack: return "120 秒无限球 · 掉球 -5 秒 · 连击归零"
        case .bossRaid: return "破盾 → 直击本体 · 每 25 秒 EMP 干扰"
        }
    }

    var detail: String {
        switch self {
        case .classic:
            return "三颗弹珠打完全部机关。点亮 C/Y/B 提升本局倍率，集满过载条触发 CYBER OVERDRIVE 双球乱斗。"
        case .timeAttack:
            return "倒计时 120 秒，弹珠无限。掉球只扣 5 秒并重置连击，冲分靠的是对虫洞与风车通道的连续掌控。"
        case .bossRaid:
            return "全息 AI Boss 带护盾与血条。击打骇客靶板与顶部倍率通道削盾，破盾后直撞本体造成巨额伤害。"
        }
    }

    var accent: String {
        switch self {
        case .classic: return "#19E7FF"
        case .timeAttack: return "#FF2BB8"
        case .bossRaid: return "#B14CFF"
        }
    }

    var accentColor: Color { Color(hex: accent) }

    var symbol: String {
        switch self {
        case .classic: return "circle.circle"
        case .timeAttack: return "timer"
        case .bossRaid: return "cpu"
        }
    }
}
