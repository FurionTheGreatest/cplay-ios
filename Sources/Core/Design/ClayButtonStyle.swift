import SwiftUI

struct ClayButtonStyle: ButtonStyle {
    var clay = Palette.terracotta
    var ink = Palette.cream
    var isWide = true

    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        let lift = configuration.isPressed ? 0 : Metrics.edge
        let shape = RoundedRectangle(cornerRadius: Metrics.corner, style: .continuous)
        configuration.label
            .font(.system(.headline, design: .rounded, weight: .bold))
            .foregroundStyle(ink)
            .multilineTextAlignment(.center)
            .padding(.horizontal, Metrics.regular)
            .padding(.vertical, Metrics.medium)
            .frame(maxWidth: isWide ? .infinity : nil, minHeight: Metrics.tap)
            .background(shape.fill(clay.top))
            .overlay(shape.strokeBorder(clay.light.opacity(0.6), lineWidth: 1.5))
            .offset(y: -lift)
            .background(shape.fill(clay.edge))
            .padding(.top, Metrics.edge)
            .opacity(isEnabled ? 1 : 0.45)
            .contentShape(Rectangle())
            .animation(.spring(duration: 0.18, bounce: 0.4), value: configuration.isPressed)
    }
}

extension ButtonStyle where Self == ClayButtonStyle {
    static var clay: ClayButtonStyle { ClayButtonStyle() }

    static var oat: ClayButtonStyle { ClayButtonStyle(clay: Palette.oat, ink: Palette.ink) }

    static func chip(_ clay: Clay = Palette.oat, ink: Color = Palette.ink) -> ClayButtonStyle {
        ClayButtonStyle(clay: clay, ink: ink, isWide: false)
    }
}

#Preview {
    VStack(spacing: Metrics.regular) {
        Button("Play") {}.buttonStyle(.clay)
        Button("Glazes") {}.buttonStyle(.oat)
        Button("Undo", systemImage: "arrow.uturn.backward") {}.buttonStyle(.chip())
        Button("Hint") {}.buttonStyle(.clay).disabled(true)
    }
    .padding(Metrics.large)
    .background(Palette.back)
}
