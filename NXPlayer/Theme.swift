import SwiftUI
import Foundation

enum Theme {
    static let bg = Color(hex: "0B0B0F")
    static let surface = Color(hex: "16161C")
    static let surface2 = Color(hex: "202028")
    static let accent = Color(hex: "E8455B")
    static let text = Color(hex: "F5F5F7")
    static let sub = Color(hex: "9A9AA5")
}

extension Color {
    init(hex: String) {
        let h = hex.trimmingCharacters(in: .alphanumerics.inverted)
        var v: UInt64 = 0
        Scanner(string: h).scanHexInt64(&v)
        let r = Double((v >> 16) & 0xFF) / 255
        let g = Double((v >> 8) & 0xFF) / 255
        let b = Double(v & 0xFF) / 255
        self.init(red: r, green: g, blue: b)
    }
}
