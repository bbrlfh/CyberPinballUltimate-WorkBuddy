import Foundation
import SwiftUI

struct BackgroundTheme: Identifiable {
    let id: String
    let name: String
    let top: Color
    let bottom: Color

    static let all: [BackgroundTheme] = [
        BackgroundTheme(id: "neon",   name: "霓虹紫",   top: AppColors.purpleTop,    bottom: AppColors.purpleBottom),
        BackgroundTheme(id: "sunset", name: "落日橙",   top: Color(red: 0.95, green: 0.45, blue: 0.35), bottom: Color(red: 0.98, green: 0.70, blue: 0.35)),
        BackgroundTheme(id: "ocean",  name: "深海蓝",   top: Color(red: 0.10, green: 0.35, blue: 0.72), bottom: Color(red: 0.20, green: 0.62, blue: 0.88)),
        BackgroundTheme(id: "mint",   name: "薄荷绿",   top: Color(red: 0.20, green: 0.72, blue: 0.58), bottom: Color(red: 0.55, green: 0.90, blue: 0.72)),
    ]
}
