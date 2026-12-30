import SwiftUI

struct NoticeCard: View {
    let text: String

    var body: some View {
        HStack(spacing: Metrics.medium) {
            Image(systemName: "lock.fill")
                .font(.system(.title3, weight: .bold))
                .foregroundStyle(Palette.plum.top)
                .accessibilityHidden(true)
            Text(text)
                .font(.system(.subheadline, design: .rounded, weight: .medium))
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(Metrics.medium)
        .background(RoundedRectangle(cornerRadius: Metrics.corner, style: .continuous).fill(Palette.card))
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    NoticeCard(text: "This gate wants n. Your next step makes U")
        .padding(Metrics.large)
        .background(Palette.back)
}
