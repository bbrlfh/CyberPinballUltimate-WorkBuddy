import Foundation
import Combine

// 单局游戏状态
final class GameState: ObservableObject {
    @Published var bet: Int = 1
    @Published var isFiring = false
    @Published var lastWin = 0
    @Published var round = 0
    @Published var ballsLeft = 10
}
