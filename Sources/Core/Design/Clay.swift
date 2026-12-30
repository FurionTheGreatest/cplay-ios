import SwiftUI

struct Clay: Equatable, Sendable {
    let top: Color
    let light: Color
    let edge: Color

    init(top: Color, light: Color, edge: Color) {
        self.top = top
        self.light = light
        self.edge = edge
    }

    init(_ top: UInt32, _ light: UInt32, _ edge: UInt32) {
        self.init(top: Color(hex: top), light: Color(hex: light), edge: Color(hex: edge))
    }
}

extension Color {
    init(hex: UInt32) {
        self.init(uiColor: UIColor(hex: hex))
    }

    init(light: UInt32, dark: UInt32) {
        self.init(uiColor: UIColor { traits in
            UIColor(hex: traits.userInterfaceStyle == .dark ? dark : light)
        })
    }
}

extension UIColor {
    private static let channelMax: CGFloat = 255

    convenience init(hex: UInt32) {
        self.init(
            red: CGFloat((hex >> 16) & 0xFF) / UIColor.channelMax,
            green: CGFloat((hex >> 8) & 0xFF) / UIColor.channelMax,
            blue: CGFloat(hex & 0xFF) / UIColor.channelMax,
            alpha: 1
        )
    }
}
