import Foundation
import SwiftUI

// 全局配色：紫蓝主色 + 金币黄 + 弹珠粉
enum AppColors {
    static let purpleTop    = Color(red: 0.36, green: 0.29, blue: 0.86)
    static let purpleBottom = Color(red: 0.55, green: 0.45, blue: 0.97)
    static let purpleDeep   = Color(red: 0.27, green: 0.20, blue: 0.66)
    static let gold         = Color(red: 1.00, green: 0.81, blue: 0.20)
    static let goldDark     = Color(red: 0.95, green: 0.55, blue: 0.10)
    static let green        = Color(red: 0.17, green: 0.73, blue: 0.39)
    static let greenDark    = Color(red: 0.09, green: 0.53, blue: 0.27)
    static let pink         = Color(red: 0.97, green: 0.32, blue: 0.55)
    static let pinkDeep     = Color(red: 0.85, green: 0.19, blue: 0.46)
    static let cyan         = Color(red: 0.22, green: 0.88, blue: 0.98)
    static let orange       = Color(red: 1.00, green: 0.62, blue: 0.13)
    static let ink          = Color(red: 0.12, green: 0.09, blue: 0.20)
    static let red          = Color(red: 1.00, green: 0.24, blue: 0.30)
    static let muted        = Color.white.opacity(0.62)
}

// 商城商品
struct ShopItem: Identifiable {
    let id: Int
    let name: String
    let cost: Int
    let symbol: String
    let tint: Color
}
