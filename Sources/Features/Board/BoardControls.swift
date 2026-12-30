import SwiftUI

struct BoardControls: View {
    let hints: Int
    let canUndo: Bool
    let canHint: Bool
    let isStuck: Bool
    let onUndo: () -> Void
    let onHint: () -> Void
    let onRestart: () -> Void
    let onRoll: (Heading) -> Void

    var body: some View {
        VStack(spacing: Metrics.medium) {
            if isStuck {
                VStack(spacing: Metrics.hair) {
                    Text("No way to the kiln")
                        .font(.system(.headline, design: .rounded, weight: .bold))
                    Text("Take a step back and try another turn")
                        .font(.system(.subheadline, design: .rounded))
                }
                .foregroundStyle(Palette.ink)
                .multilineTextAlignment(.center)
                .padding(Metrics.medium)
                .frame(maxWidth: .infinity)
                .background(RoundedRectangle(cornerRadius: Metrics.corner, style: .continuous).fill(Palette.card))
                .transition(.scale.combined(with: .opacity))
                .accessibilityElement(children: .combine)
                .accessibilityIdentifier("stuck-note")
            }
            HStack(spacing: Metrics.small) {
                Button("Undo", systemImage: "arrow.uturn.backward", action: onUndo)
                    .disabled(!canUndo)
                    .accessibilityLabel("Undo")
                    .accessibilityIdentifier("undo")
                Button(action: onHint) {
                    Label("Hint \(hints)", systemImage: "lightbulb.fill")
                }
                .disabled(!canHint)
                .accessibilityLabel("Hint, \(hints) left")
                .accessibilityIdentifier("hint")
                Button("Restart", systemImage: "arrow.counterclockwise", action: onRestart)
                    .accessibilityLabel("Restart")
                    .accessibilityIdentifier("restart")
            }
            .buttonStyle(.oat)
            .labelStyle(FittingLabelStyle())
            DPad(onRoll: onRoll)
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }
}

#Preview {
    BoardControls(
        hints: 3, canUndo: true, canHint: true, isStuck: true,
        onUndo: {}, onHint: {}, onRestart: {}, onRoll: { _ in }
    )
    .padding(Metrics.large)
    .background(Palette.back)
}
