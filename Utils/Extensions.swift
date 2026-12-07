import Foundation
import SwiftUI

extension Color {
    init(hex: UInt32, alpha: Double = 1) {
        let r = Double((hex >> 16) & 0xff) / 255
        let g = Double((hex >> 8) & 0xff) / 255
        let b = Double(hex & 0xff) / 255
        self.init(red: r, green: g, blue: b, opacity: alpha)
    }
}

extension View {
    func softShadow() -> some View {
        self.shadow(color: Color.black.opacity(0.18), radius: 10, x: 0, y: 5)
    }
}
