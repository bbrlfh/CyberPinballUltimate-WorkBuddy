import Foundation
import SwiftUI

struct GameOverView: View {
    let score: Int
    let onRestart: () -> Void
    let onClose: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.7).ignoresSafeArea()
            VStack(spacing: 20) {
                GlitchTitle(text: "GAME OVER", size: 30, color: AppColors.red)
                Text("本局得分")
                    .font(.system(size: 13, design: .monospaced))
                    .foregroundColor(.white.opacity(0.7))
                Text("\(score)")
                    .font(.system(size: 48, weight: .black, design: .monospaced))
                    .foregroundColor(AppColors.gold)
                NeonButton(title: "再来一局", symbol: "arrow.clockwise", accent: AppColors.cyan, action: onRestart)
                Button("返回首页", action: onClose)
                    .foregroundColor(.white.opacity(0.7))
                    .font(.system(size: 13))
            }
            .padding(30)
            .background(RoundedRectangle(cornerRadius: 22).fill(AppColors.purpleDeep))
            .padding(30)
        }
    }
}
