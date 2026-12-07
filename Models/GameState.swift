import Foundation
import SwiftUI

/// SpriteKit 场景与 SwiftUI HUD 之间的单向状态桥：
/// 场景写、HUD 读。所有写入都发生在 SpriteKit 的主线程 update 回调里。
final class GameState: ObservableObject {
    struct Banner: Identifiable {
        let id = UUID()
        let text: String
        let color: String
        let size: CGFloat
    }

    @Published var score: Int = 0
    @Published var multiplier: Int = 1
    @Published var combo: Int = 0
    @Published var maxCombo: Int = 0
    @Published var ballsRemaining: Int = 3
    @Published var timeRemaining: Int = Tuning.timeAttackSeconds
    @Published var bossHP: Int = Tuning.bossBaseHP
    @Published var bossMaxHP: Int = Tuning.bossBaseHP
    @Published var bossShield: Int = Tuning.bossBaseShield
    @Published var bossMaxShield: Int = Tuning.bossBaseShield
    @Published var bossPhase: Int = 1
    @Published var overdriveProgress: Double = 0
    @Published var isOverdrive = false
    @Published var overdriveRemaining: TimeInterval = 0
    @Published var charge: CGFloat = 0
    @Published var nudgeCount: Int = 0
    @Published var isTilted = false
    @Published var isPaused = false
    @Published var isGameOver = false
    @Published var shieldRemaining: TimeInterval = 0
    @Published var kickbackReady = false
    @Published var portalUses: Int = 0
    @Published var litLanes: Set<String> = []
    @Published var banner: Banner?
    @Published var toast: String?
    @Published var finalCredits: Int = 0
    @Published var finalBest: Int = 0
    @Published var isNewBest = false

    private var bannerWork: DispatchWorkItem?
    private var toastWork: DispatchWorkItem?

    func addScore(_ base: Int) -> Int {
        let gained = base * max(1, multiplier) * (isOverdrive ? 2 : 1)
        score += gained
        return gained
    }

    func bumpCombo() {
        combo += 1
        maxCombo = max(maxCombo, combo)
    }

    func resetCombo() {
        combo = 0
    }

    func addOverdrive(_ amount: Double) {
        guard !isOverdrive else { return }
        overdriveProgress = min(1, overdriveProgress + amount)
    }

    func postBanner(_ text: String, color: String = "#19E7FF", size: CGFloat = 42) {
        bannerWork?.cancel()
        let item = DispatchWorkItem { [weak self] in
            self?.banner = nil
        }
        bannerWork = item
        banner = Banner(text: text, color: color, size: size)
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5, execute: item)
    }

    func showToast(_ text: String) {
        toastWork?.cancel()
        let item = DispatchWorkItem { [weak self] in
            self?.toast = nil
        }
        toastWork = item
        toast = text
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.6, execute: item)
    }
}
