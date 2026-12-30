import SwiftUI

struct HowToPlayView: View {
    private static let pause = Duration.seconds(5)
    private static let dot: CGFloat = 8

    let isCalm: Bool

    @State private var index = 0
    @State private var touched = 0

    var body: some View {
        VStack(alignment: .leading, spacing: Metrics.small) {
            HStack(spacing: Metrics.small) {
                Text("How to play")
                    .font(.system(.headline, design: .serif, weight: .bold))
                    .foregroundStyle(Palette.ink)
                    .accessibilityAddTraits(.isHeader)
                Spacer(minLength: 0)
                step(-1, symbol: "chevron.left", label: "Previous tip", id: "previous-tip")
                step(1, symbol: "chevron.right", label: "Next tip", id: "next-tip")
            }
            TipCard(tip: GameTip.all[index])
                .id(index)
                .transition(isCalm ? .opacity : .push(from: .trailing))
                .accessibilityIdentifier("menu-tip")
            HStack(spacing: Metrics.hair) {
                ForEach(GameTip.all.indices, id: \.self) { dot in
                    Capsule()
                        .fill(dot == index ? Palette.terracotta.top : Palette.inkSoft.opacity(0.3))
                        .frame(
                            width: dot == index ? HowToPlayView.dot * 2 : HowToPlayView.dot,
                            height: HowToPlayView.dot
                        )
                }
            }
            .frame(maxWidth: .infinity)
            .accessibilityHidden(true)
        }
        .animation(.spring(duration: 0.4, bounce: 0.2), value: index)
        .task(id: touched) {
            guard !isCalm else { return }
            while !Task.isCancelled {
                try? await Task.sleep(for: HowToPlayView.pause)
                guard !Task.isCancelled else { return }
                move(1)
            }
        }
    }

    private func step(_ delta: Int, symbol: String, label: LocalizedStringKey, id: String) -> some View {
        Button {
            move(delta)
            touched += 1
        } label: {
            Image(systemName: symbol)
                .font(.system(.subheadline, weight: .bold))
                .foregroundStyle(Palette.ink)
                .frame(minWidth: Metrics.tap, minHeight: Metrics.tap)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
        .accessibilityIdentifier(id)
    }

    private func move(_ delta: Int) {
        let count = GameTip.all.count
        index = (index + delta + count) % count
    }
}

#Preview {
    HowToPlayView(isCalm: true)
        .padding(Metrics.large)
        .background(Palette.back)
}
