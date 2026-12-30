import SwiftUI

struct TipCard: View {
    static let art: CGFloat = 56

    let tip: GameTip

    var body: some View {
        HStack(spacing: Metrics.medium) {
            art
                .frame(width: TipCard.art, height: TipCard.art)
                .accessibilityHidden(true)
            Text(tip.text)
                .font(.system(.subheadline, design: .rounded, weight: .medium))
                .foregroundStyle(Palette.ink)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(Metrics.medium)
        .background(RoundedRectangle(cornerRadius: Metrics.corner, style: .continuous).fill(Palette.card))
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private var art: some View {
        switch tip.art {
        case .letter:
            ZStack {
                ClayTile(clay: Palette.oat)
                ClayLetter(quarter: 1, clay: Palette.terracotta)
            }
        case .bead:
            TileView(kind: .floor, hasBead: true, isCalm: true)
        case let .tile(kind):
            TileView(kind: kind, hasBead: false, isCalm: true)
        }
    }
}

#Preview {
    VStack {
        ForEach(GameTip.all) { tip in
            TipCard(tip: tip)
        }
    }
    .padding(Metrics.large)
    .background(Palette.back)
}
