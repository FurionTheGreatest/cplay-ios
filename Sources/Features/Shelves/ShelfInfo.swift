import SwiftUI

struct ShelfInfo: Identifiable, Sendable {
    let id: Int
    let title: LocalizedStringResource
    let notes: [LocalizedStringResource]
    let clay: Clay

    static let all: [ShelfInfo] = [
        ShelfInfo(
            id: 0,
            title: "Letter gates",
            notes: [
                "A gate lets in only its own shape",
                "The tile you just left is wet: no stepping straight back"
            ],
            clay: Palette.plum
        ),
        ShelfInfo(id: 1, title: "Wet glaze", notes: ["Glaze slides you on without a turn"], clay: Palette.teal),
        ShelfInfo(id: 2, title: "Potter's wheel", notes: ["A wheel adds one more quarter turn"], clay: Palette.butter),
        ShelfInfo(id: 3, title: "Dry clay", notes: ["Dry clay crumbles behind you"], clay: Palette.dry)
    ]
}
