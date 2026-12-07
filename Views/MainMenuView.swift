import Foundation
import SwiftUI

struct MainMenuView: View {
    @ObservedObject var manager = GameManager.shared
    @State private var activeMode: GameMode? = nil

    var body: some View {
        ZStack {
            LinearGradient(colors: [AppColors.purpleTop, AppColors.purpleBottom],
                           startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    header
                    welcomeBanner
                    announcement
                    modeCard(.crazy)
                    modeCard(.speed)
                    Spacer(minLength: 20)
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
            }
        }
        .fullScreenCover(item: $activeMode) { mode in
            GameView(mode: mode, onFinish: { activeMode = nil })
        }
    }

    private var header: some View {
        HStack(spacing: 10) {
            ZStack {
                Circle().fill(AppColors.gold)
                Image(systemName: "gamecontroller.fill")
                    .foregroundColor(.white)
            }
            .frame(width: 40, height: 40)

            CoinPill(value: manager.coins)

            Spacer()

            CoinPill(value: manager.points)
        }
    }

    private var welcomeBanner: some View {
        ZStack(alignment: .leading) {
            LinearGradient(colors: [Color(red: 0.35, green: 0.78, blue: 0.92),
                                    Color(red: 0.45, green: 0.55, blue: 0.92)],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
            HStack {
                VStack(alignment: .leading, spacing: 6) {
                    Text("欢迎体验")
                        .font(.system(size: 14, weight: .black, design: .monospaced))
                        .foregroundColor(.white)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(Color.red)
                        .cornerRadius(6)
                        .rotationEffect(.degrees(-4))
                    Text("弹玩小店")
                        .font(.system(size: 34, weight: .black, design: .rounded))
                        .foregroundColor(.white)
                        .shadow(color: .blue.opacity(0.6), radius: 6)
                }
                Spacer()
                Image(systemName: "circle.fill")
                    .font(.system(size: 54))
                    .foregroundColor(AppColors.green)
                    .shadow(color: .green.opacity(0.7), radius: 10)
            }
            .padding(20)
        }
        .frame(height: 140)
        .cornerRadius(18)
        .overlay(RoundedRectangle(cornerRadius: 18).stroke(Color.white.opacity(0.3), lineWidth: 1))
        .softShadow()
    }

    private var announcement: some View {
        HStack(spacing: 8) {
            Image(systemName: "info.circle.fill")
                .foregroundColor(AppColors.cyan)
            Text("公告")
                .font(.system(size: 12, weight: .bold, design: .monospaced))
                .foregroundColor(.white)
            Divider().frame(height: 14)
            Text("本应用提倡健康娱乐，严禁赌博")
                .font(.system(size: 12, design: .monospaced))
                .foregroundColor(.white.opacity(0.7))
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(Color.black.opacity(0.28))
        .cornerRadius(12)
    }

    private func modeCard(_ mode: GameMode) -> some View {
        Button {
            activeMode = mode
        } label: {
            HStack {
                VStack(alignment: .leading, spacing: 8) {
                    Text(mode.rawValue)
                        .font(.system(size: 26, weight: .black, design: .rounded))
                        .foregroundColor(mode == .crazy ? AppColors.orange : AppColors.cyan)
                    Text(mode.subtitle)
                        .font(.system(size: 13, design: .monospaced))
                        .foregroundColor(.gray)
                }
                Spacer()
                ZStack {
                    RoundedRectangle(cornerRadius: 14)
                        .fill(mode == .crazy ? AppColors.gold.opacity(0.25) : AppColors.cyan.opacity(0.25))
                        .frame(width: 78, height: 78)
                    Image(systemName: mode.cardSymbol)
                        .font(.system(size: 38))
                        .foregroundColor(mode == .crazy ? AppColors.gold : AppColors.cyan)
                }
            }
            .padding(18)
            .background(Color.white)
            .cornerRadius(18)
            .overlay(
                RoundedRectangle(cornerRadius: 18)
                    .stroke(mode == .crazy ? AppColors.gold.opacity(0.4) : AppColors.cyan.opacity(0.4), lineWidth: 1.5)
            )
            .softShadow()
        }
        .buttonStyle(.plain)
    }
}
