import Foundation
import SwiftUI

/// 全局持久化层：所有解锁、升级、成就、最高分、设置都走 UserDefaults。
/// 用 JSON 编码数组而非直接存 Set/Enum，避免 UserDefaults 对自定义类型的有限支持。
final class GameManager: ObservableObject {
    static let shared = GameManager()

    @Published var credits: Int
    @Published var unlockedSkins: Set<BallSkin>
    @Published var selectedSkin: BallSkin
    @Published var unlockedBackgrounds: Set<BackgroundTheme>
    @Published var selectedBackground: BackgroundTheme
    @Published var upgradeLevels: [String: Int]
    @Published var unlockedAchievements: Set<String>
    @Published var claimedAchievements: Set<String>
    @Published var highScores: [String: Int]
    @Published var soundEnabled: Bool
    @Published var hapticsEnabled: Bool
    @Published var nudgeEnabled: Bool

    private let defaults = UserDefaults.standard

    private enum Key {
        static let credits = "cp.credits"
        static let skins = "cp.skins"
        static let skin = "cp.skin"
        static let backgrounds = "cp.backgrounds"
        static let background = "cp.background"
        static let upgrades = "cp.upgrades"
        static let achievements = "cp.achievements.unlocked"
        static let claimed = "cp.achievements.claimed"
        static let highScores = "cp.highscores"
        static let sound = "cp.sound"
        static let haptics = "cp.haptics"
        static let nudge = "cp.nudge"
    }

    private init() {
        credits = defaults.integer(forKey: Key.credits)

        let savedSkins = Self.decode([BallSkin].self, Key.skins) ?? []
        let skins = Set(savedSkins + [.electricCore])
        unlockedSkins = skins
        selectedSkin = Self.decode(BallSkin.self, Key.skin).flatMap { skins.contains($0) ? $0 : nil } ?? .electricCore

        let savedBackgrounds = Self.decode([BackgroundTheme].self, Key.backgrounds) ?? []
        let backgrounds = Set(savedBackgrounds + [.nightCity])
        unlockedBackgrounds = backgrounds
        selectedBackground = Self.decode(BackgroundTheme.self, Key.background).flatMap { backgrounds.contains($0) ? $0 : nil } ?? .nightCity

        upgradeLevels = Self.decode([String: Int].self, Key.upgrades) ?? [:]
        unlockedAchievements = Set(Self.decode([String].self, Key.achievements) ?? [])
        claimedAchievements = Set(Self.decode([String].self, Key.claimed) ?? [])
        highScores = Self.decode([String: Int].self, Key.highScores) ?? [:]

        soundEnabled = Self.bool(defaults, Key.sound, fallback: true)
        hapticsEnabled = Self.bool(defaults, Key.haptics, fallback: true)
        nudgeEnabled = Self.bool(defaults, Key.nudge, fallback: true)
    }

    // MARK: - 持久化工具

    private static func decode<T: Decodable>(_ type: T.Type, _ key: String) -> T? {
        guard let data = UserDefaults.standard.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(type, from: data)
    }

    private func encode<T: Encodable>(_ value: T, _ key: String) {
        guard let data = try? JSONEncoder().encode(value) else { return }
        defaults.set(data, forKey: key)
    }

    private static func bool(_ defaults: UserDefaults, _ key: String, fallback: Bool) -> Bool {
        guard defaults.object(forKey: key) != nil else { return fallback }
        return defaults.bool(forKey: key)
    }

    private func saveAll() {
        defaults.set(credits, forKey: Key.credits)
        encode(Array(unlockedSkins), Key.skins)
        encode(selectedSkin, Key.skin)
        encode(Array(unlockedBackgrounds), Key.backgrounds)
        encode(selectedBackground, Key.background)
        encode(upgradeLevels, Key.upgrades)
        encode(Array(unlockedAchievements), Key.achievements)
        encode(Array(claimedAchievements), Key.claimed)
        encode(highScores, Key.highScores)
        defaults.set(soundEnabled, forKey: Key.sound)
        defaults.set(hapticsEnabled, forKey: Key.haptics)
        defaults.set(nudgeEnabled, forKey: Key.nudge)
    }

    // MARK: - 商店

    func level(for kind: UpgradeKind) -> Int {
        min(3, max(0, upgradeLevels[kind.rawValue] ?? 0))
    }

    func cost(for kind: UpgradeKind) -> Int? {
        let level = level(for: kind)
        guard level < 3 else { return nil }
        return kind.costs[level]
    }

    @discardableResult
    func purchaseSkin(_ skin: BallSkin) -> Bool {
        if unlockedSkins.contains(skin) {
            selectSkin(skin)
            return true
        }
        guard credits >= skin.unlockCost else { return false }
        credits -= skin.unlockCost
        unlockedSkins.insert(skin)
        selectedSkin = skin
        saveAll()
        return true
    }

    func selectSkin(_ skin: BallSkin) {
        guard unlockedSkins.contains(skin) else { return }
        selectedSkin = skin
        saveAll()
    }

    @discardableResult
    func purchaseBackground(_ theme: BackgroundTheme) -> Bool {
        if unlockedBackgrounds.contains(theme) {
            selectBackground(theme)
            return true
        }
        guard credits >= theme.unlockCost else { return false }
        credits -= theme.unlockCost
        unlockedBackgrounds.insert(theme)
        selectedBackground = theme
        saveAll()
        return true
    }

    func selectBackground(_ theme: BackgroundTheme) {
        guard unlockedBackgrounds.contains(theme) else { return }
        selectedBackground = theme
        saveAll()
    }

    @discardableResult
    func purchaseUpgrade(_ kind: UpgradeKind) -> Bool {
        guard let price = cost(for: kind), credits >= price else { return false }
        credits -= price
        upgradeLevels[kind.rawValue] = level(for: kind) + 1
        saveAll()
        return true
    }

    // MARK: - 成就

    /// 返回 true 表示首次达成，用于弹一次性提示。
    @discardableResult
    func unlockAchievement(_ id: String) -> Bool {
        guard Achievement.with(id: id) != nil, !unlockedAchievements.contains(id) else { return false }
        unlockedAchievements.insert(id)
        saveAll()
        return true
    }

    @discardableResult
    func claimAchievement(_ id: String) -> Bool {
        guard unlockedAchievements.contains(id), !claimedAchievements.contains(id),
              let achievement = Achievement.with(id: id) else { return false }
        claimedAchievements.insert(id)
        credits += achievement.reward
        saveAll()
        return true
    }

    // MARK: - 结算

    func addCredits(_ amount: Int) {
        guard amount > 0 else { return }
        credits += amount
        saveAll()
    }

    /// 每 40 分折算 1 Credit，再乘点数加成升级。Boss 阶段奖励由场景直接调用 addCredits。
    func settleScore(_ score: Int, mode: GameMode) -> (earned: Int, best: Int, isNewBest: Bool) {
        let multiplier = UpgradeKind.creditBonus.numericValue(level: level(for: .creditBonus))
        let earned = max(1, Int(Double(score) / 40.0 * multiplier))
        let previous = highScores[mode.rawValue, default: 0]
        let isNewBest = score > previous
        if isNewBest { highScores[mode.rawValue] = score }
        credits += earned
        saveAll()
        return (earned, max(previous, score), isNewBest)
    }

    func bestScore(for mode: GameMode) -> Int {
        highScores[mode.rawValue, default: 0]
    }

    func setSound(_ value: Bool) {
        soundEnabled = value
        saveAll()
    }

    func setHaptics(_ value: Bool) {
        hapticsEnabled = value
        saveAll()
    }

    func setNudge(_ value: Bool) {
        nudgeEnabled = value
        saveAll()
    }
}
