import Foundation
import SwiftUI

struct BallSkin: Identifiable {
    let id: String
    let name: String
    let color: Color

    static let all: [BallSkin] = [
        BallSkin(id: "ruby",   name: "红宝石", color: .red),
        BallSkin(id: "aqua",   name: "蓝水晶", color: AppColors.cyan),
        BallSkin(id: "gold",   name: "黄金",   color: AppColors.gold),
        BallSkin(id: "violet", name: "紫电",   color: .purple),
        BallSkin(id: "lime",   name: "青柠",   color: .green),
    ]
}
