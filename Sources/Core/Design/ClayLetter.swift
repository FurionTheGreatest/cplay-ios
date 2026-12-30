import SwiftUI

struct ClayLetter: View {
    private static let radius = 0.26
    private static let thickness = 0.74
    private static let shine = 0.13
    private static let shadowDrop = 0.42
    private static let edgeDrop = 0.22
    private static let shineTrim = 12.0
    private static let shineLift = 0.14

    let quarter: Double
    let clay: Clay

    var body: some View {
        GeometryReader { proxy in
            let radius = min(proxy.size.width, proxy.size.height) * ClayLetter.radius
            let stroke = StrokeStyle(lineWidth: radius * ClayLetter.thickness, lineCap: .round)
            let thin = StrokeStyle(lineWidth: radius * ClayLetter.shine, lineCap: .round)
            ZStack {
                ClayArc(quarter: quarter).stroke(Palette.shade, style: stroke)
                    .offset(y: radius * ClayLetter.shadowDrop)
                ClayArc(quarter: quarter).stroke(clay.edge, style: stroke)
                    .offset(y: radius * ClayLetter.edgeDrop)
                ClayArc(quarter: quarter).stroke(clay.top, style: stroke)
                ClayArc(quarter: quarter, trim: ClayLetter.shineTrim).stroke(clay.light.opacity(0.75), style: thin)
                    .offset(y: -radius * ClayLetter.shineLift)
                ClayEyes(quarter: quarter).fill(Palette.cream)
                ClayEyes(quarter: quarter, isPupil: true).fill(Palette.eye)
            }
            .frame(width: radius * 2, height: radius * 2)
            .position(x: proxy.size.width / 2, y: proxy.size.height / 2)
        }
        .accessibilityHidden(true)
    }
}

#Preview {
    HStack {
        ForEach(0 ..< 4) { quarter in
            ClayLetter(quarter: Double(quarter), clay: Glaze.clay(at: quarter))
                .frame(width: Metrics.shelfTile, height: Metrics.shelfTile)
        }
    }
    .padding(Metrics.large)
    .background(Palette.back)
}
