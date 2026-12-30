import SwiftUI

struct BoardStats: View {
    let moves: Int
    let par: Int
    let best: Int
    let beads: Int
    let allBeads: Int

    var body: some View {
        HStack(spacing: Metrics.regular) {
            Text("Moves \(moves)").accessibilityIdentifier("moves")
            Text("Best \(par)")
            if best > 0 { Text("Yours \(best)") }
            if allBeads > 0 { Text("Beads \(beads)/\(allBeads)").accessibilityIdentifier("beads") }
        }
        .font(.system(.subheadline, design: .rounded, weight: .semibold))
        .foregroundStyle(Palette.inkSoft)
        .monospacedDigit()
        .lineLimit(1)
        .minimumScaleFactor(0.5)
    }
}

#Preview {
    BoardStats(moves: 4, par: 9, best: 11, beads: 1, allBeads: 3)
        .padding(Metrics.large)
        .background(Palette.back)
}
