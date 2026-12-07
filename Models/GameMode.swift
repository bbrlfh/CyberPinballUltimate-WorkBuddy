import Foundation

enum GameMode: String, CaseIterable, Identifiable {
    case crazy = "疯狂弹珠"
    case speed = "极速模式"

    var id: String { rawValue }

    var subtitle: String {
        switch self {
        case .crazy: return "疯狂玩法，心跳加速"
        case .speed: return "极速数码版，流畅不卡顿"
        }
    }

    // 底部槽位倍率，从中心向两侧递减（中心最高）
    var slotMultipliers: [Int] {
        switch self {
        case .crazy: return [1, 5, 20, 100, 20, 5, 1]
        case .speed: return [1, 2, 5, 10, 20, 10, 5, 2, 1]
        }
    }

    var pegRows: Int {
        switch self {
        case .crazy: return 8
        case .speed: return 10
        }
    }

    var cardSymbol: String {
        switch self {
        case .crazy: return "gamecontroller.fill"
        case .speed: return "bolt.fill"
        }
    }
}
