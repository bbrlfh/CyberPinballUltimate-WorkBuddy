import Foundation
import SwiftUI

struct AchievementsView: View {
    let items: [Achievement] = [
        Achievement(id: "a1", name: "初次发射", desc: "完成第一次弹珠发射", symbol: "rocket.fill"),
        Achievement(id: "a2", name: "倍率达人", desc: "单发命中 x20 以上倍率", symbol: "star.fill"),
        Achievement(id: "a3", name: "金币收藏家", desc: "累计获得 10000 金币", symbol: "yensign.circle.fill"),
        Achievement(id: "a4", name: "常客", desc: "累计游玩 50 局", symbol: "trophy.fill"),
    ]

    var body: some View {
        ZStack {
            LinearGradient(colors: [AppColors.purpleTop, AppColors.purpleBottom],
                           startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()
            ScrollView {
                VStack(spacing: 12) {
                    ForEach(items) { item in
                        HStack(spacing: 14) {
                            Image(systemName: item.symbol)
                                .font(.system(size: 26))
                                .foregroundColor(AppColors.gold)
                                .frame(width: 44, height: 44)
                                .background(Color.white.opacity(0.15))
                                .cornerRadius(12)
                            VStack(alignment: .leading, spacing: 3) {
                                Text(item.name)
                                    .font(.system(size: 15, weight: .bold))
                                    .foregroundColor(.white)
                                Text(item.desc)
                                    .font(.system(size: 12))
                                    .foregroundColor(.white.opacity(0.65))
                            }
                            Spacer()
                        }
                        .padding(14)
                        .background(Color.white.opacity(0.10))
                        .cornerRadius(14)
                    }
                }
                .padding(16)
            }
            .navigationTitle("成就")
        }
    }
}
