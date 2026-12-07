import Foundation
import SwiftUI

enum UpgradeKind: String, CaseIterable, Identifiable, Codable {
    case shieldDuration
    case overdriveEfficiency
    case creditBonus

    var id: String { rawValue }

    var title: String {
        switch self {
        case .shieldDuration: return "开局激光护盾"
        case .overdriveEfficiency: return "过载充能效率"
        case .creditBonus: return "赛博点数加成"
        }
    }

    var englishTitle: String {
        switch self {
        case .shieldDuration: return "LASER SHIELD"
        case .overdriveEfficiency: return "OVERDRIVE CAPACITOR"
        case .creditBonus: return "CREDIT MULTIPLIER"
        }
    }

    var detail: String {
        switch self {
        case .shieldDuration: return "每颗球开局时底部护盾存在时间，期间掉球自动弹回"
        case .overdriveEfficiency: return "所有过载条充能收益按等级加成"
        case .creditBonus: return "每局结算的 Credits 按等级乘算"
        }
    }

    var symbol: String {
        switch self {
        case .shieldDuration: return "shield.left"
        case .overdriveEfficiency: return "bolt.heart"
        case .creditBonus: return "bitcoinsign.circle"
        }
    }

    var costs: [Int] {
        switch self {
        case .shieldDuration: return [900, 2200, 4500]
        case .overdriveEfficiency: return [1100, 2600, 5000]
        case .creditBonus: return [1400, 3200, 6000]
        }
    }

    func displayValue(level: Int) -> String {
        let clamped = max(0, min(3, level))
        switch self {
        case .shieldDuration:
            let values = [10, 14, 18, 18]
            return "\(values[clamped]) 秒"
        case .overdriveEfficiency:
            let values = [0, 25, 50, 50]
            return "+\(values[clamped])%"
        case .creditBonus:
            let values = [1.0, 1.3, 1.6, 1.6]
            return String(format: "x%.1f", values[clamped])
        }
    }

    /// 等级 0/1/2/3 → 实际数值，供场景与结算直接消费，不做字符串解析。
    func numericValue(level: Int) -> Double {
        let clamped = max(0, min(3, level))
        switch self {
        case .shieldDuration: return [10, 14, 18, 18][clamped]
        case .overdriveEfficiency: return [0, 0.25, 0.5, 0.5][clamped]
        case .creditBonus: return [1.0, 1.3, 1.6, 1.6][clamped]
        }
    }
}
