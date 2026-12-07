import Foundation
import SwiftUI

enum BackgroundTheme: String, CaseIterable, Identifiable, Codable {
    case nightCity
    case dataRain
    case pulsar

    var id: String { rawValue }

    var name: String {
        switch self {
        case .nightCity: return "夜之城透视网格"
        case .dataRain: return "数据暴雨"
        case .pulsar: return "脉冲星云"
        }
    }

    var englishName: String {
        switch self {
        case .nightCity: return "NIGHT CITY GRID"
        case .dataRain: return "DATA RAIN"
        case .pulsar: return "PULSAR NEBULA"
        }
    }

    var description: String {
        switch self {
        case .nightCity: return "滚动透视网格 + 城市剪影 + 扫描线"
        case .dataRain: return "下落二进制代码雨，速度随撞击加快"
        case .pulsar: return "随撞击扩散的同心圆波纹"
        }
    }

    var unlockCost: Int {
        switch self {
        case .nightCity: return 0
        case .dataRain: return 1600
        case .pulsar: return 3000
        }
    }

    var tintHex: String {
        switch self {
        case .nightCity: return "#19E7FF"
        case .dataRain: return "#6BFF4D"
        case .pulsar: return "#B14CFF"
        }
    }

    var tintColor: Color { Color(hex: tintHex) }
}
