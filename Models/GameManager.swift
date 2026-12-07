import Foundation
import Combine

// 全局持久化数据（金币、积分、背包）
final class GameManager: ObservableObject {
    static let shared = GameManager()

    @Published var coins: Int {
        didSet { UserDefaults.standard.set(coins, forKey: "gm_coins") }
    }
    @Published var points: Int {
        didSet { UserDefaults.standard.set(points, forKey: "gm_points") }
    }
    @Published var inventory: [Int] {
        didSet { UserDefaults.standard.set(inventory, forKey: "gm_inv") }
    }
    @Published var skinID: String {
        didSet { UserDefaults.standard.set(skinID, forKey: "gm_skin") }
    }
    @Published var themeID: String {
        didSet { UserDefaults.standard.set(themeID, forKey: "gm_theme") }
    }
    @Published var soundEnabled: Bool {
        didSet { UserDefaults.standard.set(soundEnabled, forKey: "gm_sound") }
    }

    private init() {
        let u = UserDefaults.standard
        coins    = u.object(forKey: "gm_coins") as? Int ?? 6640
        points   = u.object(forKey: "gm_points") as? Int ?? 119
        inventory = u.object(forKey: "gm_inv") as? [Int] ?? []
        skinID   = u.object(forKey: "gm_skin") as? String ?? "ruby"
        themeID  = u.object(forKey: "gm_theme") as? String ?? "neon"
        soundEnabled = u.object(forKey: "gm_sound") as? Bool ?? true
    }

    func addReward(_ amount: Int) {
        coins += amount
        points += amount
    }

    func redeem(_ item: ShopItem) -> Bool {
        guard points >= item.cost else { return false }
        points -= item.cost
        inventory.append(item.id)
        return true
    }
}
