import SwiftUI

struct StarsRow: View {
    let earned: Int
    var size = Metrics.starSmall

    var body: some View {
        HStack(spacing: size / 6) {
            ForEach(0 ..< Shelves.maxStars, id: \.self) { index in
                Image(systemName: index < earned ? "star.fill" : "star")
                    .resizable()
                    .scaledToFit()
                    .frame(width: size, height: size)
                    .foregroundStyle(index < earned ? Palette.gold : Palette.inkSoft.opacity(0.45))
                    .scaleEffect(index < earned ? 1 : 0.8)
                    .animation(.spring(duration: 0.35, bounce: 0.55), value: earned)
            }
        }
        .accessibilityHidden(true)
    }
}

#Preview {
    VStack(spacing: Metrics.regular) {
        StarsRow(earned: 2)
        StarsRow(earned: 3, size: Metrics.starLarge)
    }
    .padding(Metrics.large)
    .background(Palette.back)
}
