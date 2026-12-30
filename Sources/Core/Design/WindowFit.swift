import SwiftUI

enum WindowFit {
    static let comfort: CGFloat = 660
    static let most: CGFloat = 1.8

    static func scale(for size: CGSize) -> CGFloat {
        let short = min(size.width, size.height)
        return min(max(short / comfort, 1), most)
    }
}

private struct WindowFitted: ViewModifier {
    func body(content: Content) -> some View {
        GeometryReader { proxy in
            let scale = WindowFit.scale(for: proxy.size)
            content
                .frame(width: proxy.size.width / scale, height: proxy.size.height / scale)
                .scaleEffect(scale)
                .frame(width: proxy.size.width, height: proxy.size.height)
        }
    }
}

extension View {
    func fittedToWindow() -> some View {
        modifier(WindowFitted())
    }
}

#Preview {
    Text(verbatim: "Cplay")
        .font(.system(.largeTitle, design: .serif, weight: .bold))
        .fittedToWindow()
        .background(Palette.back)
}
