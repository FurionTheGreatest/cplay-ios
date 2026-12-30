import SwiftUI

struct FittingLabelStyle: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: Metrics.small) {
                configuration.icon
                configuration.title.lineLimit(1).fixedSize()
            }
            configuration.icon
        }
    }
}

#Preview {
    HStack {
        Button("Undo", systemImage: "arrow.uturn.backward") {}
        Button("Restart", systemImage: "arrow.counterclockwise") {}
    }
    .buttonStyle(.oat)
    .labelStyle(FittingLabelStyle())
    .padding(Metrics.large)
    .background(Palette.back)
}
