import SwiftUI

struct ClayEyes: Shape {
    private static let spread = 0.25
    private static let white = 0.19
    private static let pupil = 0.1
    private static let glance = 0.05

    var quarter: Double
    var isPupil = false

    var animatableData: Double {
        get { quarter }
        set { quarter = newValue }
    }

    func path(in rect: CGRect) -> Path {
        let radius = min(rect.width, rect.height) / 2
        let angle = Double.pi + quarter * Double.pi / 2
        let across = abs(cos(angle))
        let anchor = CGPoint(x: rect.midX + cos(angle) * radius, y: rect.midY + sin(angle) * radius)
        var path = Path()
        for side in [-1.0, 1.0] {
            let centre = CGPoint(
                x: anchor.x + side * radius * ClayEyes.spread * (1 - across),
                y: anchor.y + side * radius * ClayEyes.spread * across
            )
            let size = radius * (isPupil ? ClayEyes.pupil : ClayEyes.white)
            let shift = isPupil ? radius * ClayEyes.glance : 0
            path.addEllipse(in: CGRect(
                x: centre.x - size + shift,
                y: centre.y - size,
                width: size * 2,
                height: size * 2
            ))
        }
        return path
    }
}

#Preview {
    ClayEyes(quarter: 0)
        .fill(Palette.ink)
        .frame(width: Metrics.hero, height: Metrics.hero)
        .padding(Metrics.huge)
}
