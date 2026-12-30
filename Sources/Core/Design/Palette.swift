import SwiftUI

enum Palette {
    static let back = Color(light: 0xF6E7D0, dark: 0x1F151B)
    static let table = Color(light: 0xECCDA4, dark: 0x2C1E26)
    static let card = Color(light: 0xFFF4E0, dark: 0x3A2933)
    static let ink = Color(light: 0x4A2633, dark: 0xF6E7D0)
    static let inkSoft = Color(light: 0x765062, dark: 0xCDB3A6)
    static let cream = Color(hex: 0xFFF4E0)
    static let eye = Color(hex: 0x4A2633)
    static let gold = Color(hex: 0xF2BE4E)
    static let shade = Color(light: 0x4A2633, dark: 0x000000).opacity(0.22)
    static let veil = Color(light: 0x4A2633, dark: 0x000000).opacity(0.55)

    static let oat = Clay(
        top: Color(light: 0xF7E4C6, dark: 0x6A5247),
        light: Color(light: 0xFFF6E6, dark: 0x846A5C),
        edge: Color(light: 0xC39A6B, dark: 0x3B2B25)
    )
    static let dry = Clay(
        top: Color(light: 0xD9B08C, dark: 0x8C6C55),
        light: Color(light: 0xEBCDB0, dark: 0xA5856D),
        edge: Color(light: 0x9A6E4C, dark: 0x4E3929)
    )
    static let teal = Clay(0x3FA79A, 0x8FDCD0, 0x1F6A63)
    static let plum = Clay(0x7A3B5C, 0xA2597F, 0x4A2138)
    static let butter = Clay(0xF2BE4E, 0xFFE39A, 0xB47C1C)
    static let terracotta = Clay(0xD9643A, 0xF6A67E, 0x97391C)
}
