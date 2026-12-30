import SwiftUI

struct ClayTile: View {
    private static let pad = 0.045
    private static let edge = 0.11
    private static let round = 0.2
    private static let inset = 0.03

    let clay: Clay

    var body: some View {
        GeometryReader { proxy in
            let side = min(proxy.size.width, proxy.size.height)
            let edge = side * ClayTile.edge
            let shape = RoundedRectangle(cornerRadius: side * ClayTile.round, style: .continuous)
            ZStack {
                shape.fill(Palette.shade).offset(y: edge * 1.1)
                shape.fill(clay.edge).offset(y: edge * 0.6)
                shape.fill(clay.light).offset(y: -edge * 0.4)
                shape.fill(clay.top).padding(side * ClayTile.inset).offset(y: -edge * 0.25)
            }
            .padding(side * ClayTile.pad)
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
    }
}

#Preview {
    HStack {
        ClayTile(clay: Palette.oat)
        ClayTile(clay: Palette.plum)
        ClayTile(clay: Palette.teal)
    }
    .frame(height: Metrics.shelfTile)
    .padding(Metrics.large)
    .background(Palette.back)
}
