import SwiftUI

struct DPad: View {
    var prefix = ""
    let onRoll: (Heading) -> Void

    var body: some View {
        Grid(horizontalSpacing: Metrics.hair, verticalSpacing: Metrics.hair) {
            GridRow {
                Color.clear.gridCellUnsizedAxes([.horizontal, .vertical])
                key(.up, symbol: "arrow.up", label: "Roll up", id: "roll-up")
                Color.clear.gridCellUnsizedAxes([.horizontal, .vertical])
            }
            GridRow {
                key(.left, symbol: "arrow.left", label: "Roll left", id: "roll-left")
                key(.down, symbol: "arrow.down", label: "Roll down", id: "roll-down")
                key(.right, symbol: "arrow.right", label: "Roll right", id: "roll-right")
            }
        }
    }

    private func key(_ heading: Heading, symbol: String, label: LocalizedStringKey, id: String) -> some View {
        Button {
            onRoll(heading)
        } label: {
            Image(systemName: symbol)
                .frame(minWidth: Metrics.large, minHeight: Metrics.large)
        }
        .buttonStyle(.chip())
        .accessibilityLabel(label)
        .accessibilityIdentifier(prefix + id)
    }
}

#Preview {
    DPad(onRoll: { _ in })
        .padding(Metrics.large)
        .background(Palette.back)
}
