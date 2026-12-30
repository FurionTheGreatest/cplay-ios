import SwiftUI

struct Glaze: Identifiable, Sendable {
    let id: Int
    let name: LocalizedStringResource
    let clay: Clay
    let opensAt: Int

    static let all: [Glaze] = [
        Glaze(id: 0, name: "Terracotta", clay: Palette.terracotta, opensAt: 0),
        Glaze(id: 1, name: "Lagoon", clay: Clay(0x2F8FB0, 0x8AD3E6, 0x175468), opensAt: 12),
        Glaze(id: 2, name: "Butter", clay: Clay(0xE9A82B, 0xFFE08E, 0x98650F), opensAt: 28),
        Glaze(id: 3, name: "Plum", clay: Clay(0x93497A, 0xD08DB8, 0x552443), opensAt: 50),
        Glaze(id: 4, name: "Moss", clay: Clay(0x6D8F3C, 0xB6D183, 0x3E5620), opensAt: 80),
        Glaze(id: 5, name: "Night kiln", clay: Clay(0x3B4275, 0x8F98D6, 0x1D2144), opensAt: 110)
    ]

    static func clay(at index: Int) -> Clay {
        all.indices.contains(index) ? all[index].clay : Palette.terracotta
    }
}
