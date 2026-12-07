import Foundation
import SwiftUI

struct ContentView: View {
    @State private var tab: Int = 0

    var body: some View {
        ZStack(alignment: .bottom) {
            TabView(selection: $tab) {
                MainMenuView()
                    .tag(0)
                GarageView()
                    .tag(1)
                SettingsView()
                    .tag(2)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))

            // 自定义底部导航
            HStack {
                tabButton(index: 0, icon: "house.fill", title: "首页")
                Spacer()
                tabButton(index: 1, icon: "bag.fill", title: "商城")
                Spacer()
                tabButton(index: 2, icon: "face.smiling.fill", title: "我的")
            }
            .padding(.horizontal, 40)
            .padding(.vertical, 12)
            .background(Color.white)
            .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: -3)
        }
        .edgesIgnoringSafeArea(.bottom)
    }

    private func tabButton(index: Int, icon: String, title: String) -> some View {
        Button {
            tab = index
        } label: {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 20))
                Text(title)
                    .font(.system(size: 10, weight: .semibold))
            }
            .foregroundColor(tab == index ? AppColors.purpleTop : .gray)
            .frame(minWidth: 56)
        }
        .buttonStyle(.plain)
    }
}
