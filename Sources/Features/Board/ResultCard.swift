import SwiftUI

struct ResultCard: View {
    struct Summary: Equatable {
        let stars: Int
        let shownStars: Int
        let moves: Int
        let par: Int
        let gotHint: Bool
        let isRecord: Bool
        let isDaily: Bool
        let streak: Int
        let hasNext: Bool
    }

    enum Choice {
        case next, replay, again, shelf, home
    }

    let summary: Summary
    let onChoice: (Choice) -> Void

    var body: some View {
        VStack(spacing: Metrics.regular) {
            StarsRow(earned: summary.shownStars, size: Metrics.starLarge)
            Text(title)
                .font(.system(.title, design: .serif, weight: .bold))
                .foregroundStyle(Palette.ink)
                .multilineTextAlignment(.center)
                .accessibilityAddTraits(.isHeader)
                .accessibilityValue("\(summary.stars) of \(Shelves.maxStars) stars")
                .accessibilityIdentifier("result-title")
            Text("^[\(summary.moves) move](inflect: true), best is \(summary.par)")
                .font(.system(.body, design: .rounded))
                .foregroundStyle(Palette.inkSoft)
            badges
            buttons
        }
        .padding(Metrics.large)
        .frame(maxWidth: Metrics.panel)
        .background(RoundedRectangle(cornerRadius: Metrics.large, style: .continuous).fill(Palette.card))
        .background(
            RoundedRectangle(cornerRadius: Metrics.large, style: .continuous)
                .fill(Palette.oat.edge)
                .offset(y: Metrics.edge)
        )
        .padding(Metrics.large)
        .accessibilityElement(children: .contain)
    }

    private var title: LocalizedStringKey {
        switch summary.stars {
        case Shelves.maxStars: "Fired to perfection"
        case 2: "A fine piece"
        default: "Out of the kiln"
        }
    }

    @ViewBuilder
    private var badges: some View {
        if summary.gotHint { badge("+1 hint", symbol: "lightbulb.fill") }
        if summary.isRecord { badge("New personal best", symbol: "trophy.fill") }
        if summary.isDaily, summary.streak > 0 {
            Label {
                Text("^[\(summary.streak) day](inflect: true) in a row")
            } icon: {
                Image(systemName: "flame.fill")
            }
            .font(.system(.subheadline, design: .rounded, weight: .semibold))
            .foregroundStyle(Palette.terracotta.top)
        }
    }

    private func badge(_ text: LocalizedStringKey, symbol: String) -> some View {
        Label(text, systemImage: symbol)
            .font(.system(.subheadline, design: .rounded, weight: .semibold))
            .foregroundStyle(Palette.terracotta.top)
    }

    private var buttons: some View {
        VStack(spacing: Metrics.small) {
            if summary.hasNext {
                Button("Next board") { onChoice(.next) }
                    .buttonStyle(.clay)
                    .accessibilityIdentifier("next-board")
            }
            Button("Watch the replay", systemImage: "play.circle") { onChoice(.replay) }
                .buttonStyle(.oat)
            Button("Play again") { onChoice(.again) }
                .buttonStyle(.oat)
            if summary.isDaily {
                Button("Home") { onChoice(.home) }.buttonStyle(.oat)
            } else {
                Button("To the shelf") { onChoice(.shelf) }
                    .buttonStyle(.oat)
                    .accessibilityIdentifier("to-shelf")
            }
        }
    }
}

#Preview {
    ResultCard(
        summary: ResultCard.Summary(
            stars: 3, shownStars: 3, moves: 9, par: 9, gotHint: true,
            isRecord: true, isDaily: false, streak: 0, hasNext: true
        ),
        onChoice: { _ in }
    )
    .background(Palette.back)
}
