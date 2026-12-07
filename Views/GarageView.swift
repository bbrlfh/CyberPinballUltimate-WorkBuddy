import Foundation
import SwiftUI

struct GarageView: View {
    @ObservedObject var manager = GameManager.shared
    private let columns = [GridItem(.flexible()), GridItem(.flexible())]

    private let items: [ShopItem] = [
        ShopItem(id: 1, name: "公牛桌面风扇", cost: 1200, symbol: "fan", tint: .gray),
        ShopItem(id: 2, name: "三丽鸥系列单面镜子", cost: 25, symbol: "mirror", tint: .pink),
        ShopItem(id: 3, name: "公主指甲贴儿童卡通", cost: 35, symbol: "sparkles", tint: .purple),
        ShopItem(id: 4, name: "中国龙拼装多关节可动", cost: 48, symbol: "puzzlepiece", tint: .orange),
        ShopItem(id: 5, name: "飞鸟乐园拼图", cost: 60, symbol: "bird", tint: .blue),
        ShopItem(id: 6, name: "创意收纳盒", cost: 88, symbol: "shippingbox", tint: .green),
    ]

    var body: some View {
        ZStack {
            LinearGradient(colors: [AppColors.purpleTop, AppColors.purpleBottom],
                           startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()

            VStack(spacing: 0) {
                HStack {
                    Spacer()
                    CoinPill(value: manager.points)
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)

                Text("兑换商城")
                    .font(.system(size: 24, weight: .black, design: .rounded))
                    .foregroundColor(.white)

                ScrollView(showsIndicators: false) {
                    LazyVGrid(columns: columns, spacing: 14) {
                        ForEach(items) { item in
                            shopCard(item)
                        }
                    }
                    .padding(16)
                }
            }
        }
    }

    private func shopCard(_ item: ShopItem) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.white.opacity(0.9))
                    .frame(height: 110)
                Image(systemName: item.symbol)
                    .font(.system(size: 44))
                    .foregroundColor(item.tint)
            }
            Text(item.name)
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(.primary)
                .lineLimit(2)
                .frame(height: 34, alignment: .top)
            HStack {
                Text("\(item.cost)积分")
                    .font(.system(size: 12, weight: .bold, design: .monospaced))
                    .foregroundColor(AppColors.purpleDeep)
                Spacer()
                Button {
                    _ = manager.redeem(item)
                } label: {
                    Text("兑换")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 5)
                        .background(
                            Capsule().fill(manager.points >= item.cost ? AppColors.green : Color.gray)
                        )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(10)
        .background(Color.white)
        .cornerRadius(16)
        .softShadow()
    }
}
