import Foundation

struct Achievement: Identifiable, Codable, Hashable {
    let id: String
    let title: String
    let detail: String
    let reward: Int
    let symbol: String

    static let all: [Achievement] = [
        Achievement(id: "first_multiball",
                    title: "首次触发多球",
                    detail: "让 CYBER OVERDRIVE 过载条充满一次",
                    reward: 500,
                    symbol: "circle.3"),
        Achievement(id: "score_10000",
                    title: "单局破 10000 分",
                    detail: "任意模式单局得分达到 10000",
                    reward: 800,
                    symbol: "chart.line.uptrend.xyaxis"),
        Achievement(id: "first_boss",
                    title: "击败首个 Boss",
                    detail: "在 BOSS RAID 中击破第一阶段的 AI 核心",
                    reward: 1200,
                    symbol: "cpu"),
        Achievement(id: "cyber_multiplier",
                    title: "三灯全亮",
                    detail: "同一局点亮 C / Y / B 三条倍率通道",
                    reward: 600,
                    symbol: "lightbulb.led.on"),
        Achievement(id: "combo_twelve",
                    title: "连锁骇入",
                    detail: "达成 12 连击不断链",
                    reward: 900,
                    symbol: "link"),
        Achievement(id: "portal_master",
                    title: "虫洞常客",
                    detail: "单局使用量子虫洞 3 次",
                    reward: 700,
                    symbol: "arrow.triangle.turn.up.right.diamond")
    ]

    static func with(id: String) -> Achievement? {
        all.first { $0.id == id }
    }
}
