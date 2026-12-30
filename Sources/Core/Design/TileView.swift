import SwiftUI

enum TileKind: Equatable, Sendable {
    case empty, floor, wet, glaze, wheel, dry
    case gate(Int, isOpen: Bool)
    case kiln(Int, isOpen: Bool)
}

struct TileView: View {
    private static let mark = 0.34
    private static let engraving = 0.44
    private static let groove = 0.13
    private static let bead = 0.26
    private static let lift = 0.04

    let kind: TileKind
    let hasBead: Bool
    let isCalm: Bool

    @State private var isGlowing = false

    var body: some View {
        GeometryReader { proxy in
            let side = min(proxy.size.width, proxy.size.height)
            ZStack {
                if let clay {
                    ZStack {
                        ClayTile(clay: clay)
                        decoration(side: side).offset(y: -side * TileView.lift)
                        if hasBead {
                            bead(side: side)
                                .offset(y: -side * TileView.lift)
                                .transition(.scale.combined(with: .opacity))
                        }
                    }
                    .transition(.scale(scale: 0.4).combined(with: .opacity))
                }
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
    }

    private var clay: Clay? {
        switch kind {
        case .empty: nil
        case .floor, .wet, .wheel: Palette.oat
        case .glaze: Palette.teal
        case .dry: Palette.dry
        case .gate: Palette.plum
        case .kiln: Palette.butter
        }
    }

    @ViewBuilder
    private func decoration(side: CGFloat) -> some View {
        switch kind {
        case .empty, .floor:
            EmptyView()
        case .wet:
            symbol("drop.fill", side: side).foregroundStyle(Palette.teal.top.opacity(0.8))
        case .glaze:
            symbol("water.waves", side: side).foregroundStyle(Palette.teal.light)
        case .wheel:
            symbol("arrow.clockwise.circle.fill", side: side * 1.4).foregroundStyle(Palette.plum.top.opacity(0.75))
        case .dry:
            symbol("bolt.horizontal.fill", side: side).foregroundStyle(Palette.dry.edge.opacity(0.8))
        case let .gate(shape, isOpen):
            engraved(shape, side: side, dark: isOpen ? Palette.cream : Palette.plum.edge, light: Palette.plum.light)
                .overlay(alignment: .topTrailing) {
                    symbol(isOpen ? "lock.open.fill" : "lock.fill", side: side * 0.7)
                        .foregroundStyle(isOpen ? Palette.gold : Palette.plum.light)
                        .offset(x: side * 0.2, y: -side * 0.2)
                }
        case let .kiln(shape, isOpen):
            engraved(shape, side: side, dark: Palette.butter.edge, light: Palette.cream)
                .overlay(alignment: .topTrailing) {
                    symbol("flame.fill", side: side * 0.7)
                        .foregroundStyle(isOpen ? Palette.terracotta.top : Palette.butter.edge)
                        .opacity(isOpen && isGlowing ? 0.55 : 1)
                        .offset(x: side * 0.2, y: -side * 0.2)
                }
                .onAppear {
                    guard !isCalm else { return }
                    withAnimation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true)) { isGlowing = true }
                }
        }
    }

    private func symbol(_ name: String, side: CGFloat) -> some View {
        Image(systemName: name)
            .resizable()
            .scaledToFit()
            .frame(width: side * TileView.mark, height: side * TileView.mark)
    }

    private func engraved(_ shape: Int, side: CGFloat, dark: Color, light: Color) -> some View {
        let stroke = StrokeStyle(lineWidth: side * TileView.groove, lineCap: .round)
        return ZStack {
            ClayArc(quarter: Double(shape)).stroke(light, style: stroke).offset(y: side * 0.03)
            ClayArc(quarter: Double(shape)).stroke(dark, style: stroke)
        }
        .frame(width: side * TileView.engraving, height: side * TileView.engraving)
    }

    private func bead(side: CGFloat) -> some View {
        Circle()
            .fill(Palette.gold)
            .overlay(Circle().strokeBorder(Palette.butter.edge, lineWidth: side * 0.03))
            .overlay(alignment: .topLeading) {
                Circle().fill(Palette.cream.opacity(0.9)).frame(width: side * 0.07).offset(
                    x: side * 0.05,
                    y: side * 0.05
                )
            }
            .frame(width: side * TileView.bead, height: side * TileView.bead)
    }
}

#Preview {
    HStack {
        TileView(kind: .floor, hasBead: true, isCalm: true)
        TileView(kind: .gate(1, isOpen: false), hasBead: false, isCalm: true)
        TileView(kind: .gate(1, isOpen: true), hasBead: false, isCalm: true)
        TileView(kind: .kiln(3, isOpen: true), hasBead: false, isCalm: true)
        TileView(kind: .glaze, hasBead: false, isCalm: true)
        TileView(kind: .wheel, hasBead: false, isCalm: true)
        TileView(kind: .dry, hasBead: false, isCalm: true)
    }
    .frame(height: Metrics.shelfTile)
    .padding(Metrics.large)
    .background(Palette.back)
}
