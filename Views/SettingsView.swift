import Foundation
import SwiftUI

struct SettingsView: View {
    @ObservedObject var manager = GameManager.shared
    @State private var showSound = true

    var body: some View {
        ZStack {
            LinearGradient(colors: [AppColors.purpleTop, AppColors.purpleBottom],
                           startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    profileCard
                    coinCard
                    menuList
                }
                .padding(16)
            }
        }
        .onAppear { showSound = manager.soundEnabled }
    }

    private var profileCard: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle().fill(AppColors.gold)
                Image(systemName: "person.fill")
                    .foregroundColor(.white)
            }
            .frame(width: 64, height: 64)
            VStack(alignment: .leading, spacing: 4) {
                Text("tester004")
                    .font(.system(size: 20, weight: .black, design: .rounded))
                    .foregroundColor(.white)
                Text("我的积分 \(manager.points)")
                    .font(.system(size: 13, design: .monospaced))
                    .foregroundColor(AppColors.gold)
            }
            Spacer()
        }
        .padding(16)
        .background(Color.white.opacity(0.12))
        .cornerRadius(18)
    }

    private var coinCard: some View {
        HStack {
            Image(systemName: "yensign.circle.fill")
                .font(.system(size: 40))
                .foregroundColor(AppColors.goldDark)
            VStack(alignment: .leading) {
                Text("我的金币")
                    .font(.system(size: 12))
                    .foregroundColor(.gray)
                Text("\(manager.coins)")
                    .font(.system(size: 26, weight: .black, design: .monospaced))
                    .foregroundColor(.orange)
            }
            Spacer()
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(18)
    }

    private var menuList: some View {
        VStack(spacing: 0) {
            menuRow(icon: "doc.text.fill", color: .blue, title: "我的订单")
            menuRow(icon: "map.fill", color: .orange, title: "我的地址")
            Toggle(isOn: $showSound) {
                HStack(spacing: 12) {
                    Image(systemName: "speaker.wave.2.fill")
                        .foregroundColor(.purple)
                        .frame(width: 24)
                    Text("音效")
                        .foregroundColor(.primary)
                }
            }
            .padding(.vertical, 12)
            .onChange(of: showSound) { value in
                manager.soundEnabled = value
            }
            menuRow(icon: "doc.text.fill", color: .green, title: "用户协议与隐私条款")
        }
        .background(Color.white)
        .cornerRadius(18)
    }

    private func menuRow(icon: String, color: Color, title: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(color)
                .frame(width: 24)
            Text(title)
                .foregroundColor(.primary)
            Spacer()
            Image(systemName: "chevron.right")
                .foregroundColor(.gray)
        }
        .padding(.vertical, 12)
    }
}
