import SwiftUI

struct PauseCard: View {
    let onResume: () -> Void
    let onRestart: () -> Void
    let onLeave: () -> Void

    var body: some View {
        VStack(spacing: Metrics.regular) {
            Text("Paused")
                .font(.system(.title, design: .serif, weight: .bold))
                .foregroundStyle(Palette.ink)
                .accessibilityAddTraits(.isHeader)
            Button("Resume", action: onResume).buttonStyle(.clay)
            Button("Restart", action: onRestart).buttonStyle(.oat)
            Button("Leave the board", action: onLeave).buttonStyle(.oat)
        }
        .padding(Metrics.large)
        .frame(maxWidth: Metrics.panel)
        .background(RoundedRectangle(cornerRadius: Metrics.large, style: .continuous).fill(Palette.card))
        .padding(Metrics.large)
    }
}

#Preview {
    PauseCard(onResume: {}, onRestart: {}, onLeave: {})
        .background(Palette.back)
}
