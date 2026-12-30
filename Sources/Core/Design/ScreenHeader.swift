import SwiftUI

struct ScreenHeader<Trailing: View>: View {
    let title: LocalizedStringKey
    let onBack: () -> Void
    @ViewBuilder var trailing: Trailing

    var body: some View {
        HStack(spacing: Metrics.medium) {
            Button(action: onBack) {
                Image(systemName: "chevron.left")
            }
            .buttonStyle(.chip())
            .accessibilityLabel("Back")
            .accessibilityIdentifier("back")
            Text(title)
                .font(.system(.title2, design: .serif, weight: .bold))
                .foregroundStyle(Palette.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: Metrics.small)
            trailing
        }
    }
}

#Preview {
    ScreenHeader(title: "Glazes", onBack: {}, trailing: { StarsRow(earned: 2) })
        .padding(Metrics.large)
        .background(Palette.back)
}
