import SwiftUI

struct ClayArc: Shape {
    static let sweep = 270.0
    static let quarterDegrees = 90.0
    static let lead = 45.0

    var quarter: Double
    var trim = 0.0

    var animatableData: Double {
        get { quarter }
        set { quarter = newValue }
    }

    func path(in rect: CGRect) -> Path {
        let start = ClayArc.lead + quarter * ClayArc.quarterDegrees + trim
        var path = Path()
        path.addArc(
            center: CGPoint(x: rect.midX, y: rect.midY),
            radius: min(rect.width, rect.height) / 2,
            startAngle: .degrees(start),
            endAngle: .degrees(start + ClayArc.sweep - trim * 2),
            clockwise: false
        )
        return path
    }
}

#Preview {
    ClayArc(quarter: 0)
        .stroke(Palette.terracotta.top, style: StrokeStyle(lineWidth: Metrics.large, lineCap: .round))
        .frame(width: Metrics.hero, height: Metrics.hero)
        .padding(Metrics.huge)
}
