import SwiftUI

struct GlazesView: View {
    @Environment(ProgressKeeper.self) private var keeper
    @Environment(Router.self) private var router
    @Environment(Feel.self) private var feel
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        ZStack {
            StudioBackground()
            ScrollView {
                VStack(alignment: .leading, spacing: Metrics.large) {
                    ScreenHeader(title: "Glazes", onBack: { router.back() }, trailing: { EmptyView() })
                    LazyVGrid(
                        columns: columns,
                        spacing: Metrics.medium
                    ) {
                        ForEach(Glaze.all) { glaze in
                            card(glaze)
                        }
                    }
                }
                .padding(Metrics.large)
                .frame(maxWidth: Metrics.column * 1.6)
                .frame(maxWidth: .infinity)
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .animation(.spring(duration: 0.3, bounce: 0.3), value: keeper.progress.glaze)
    }

    private var columns: [GridItem] {
        if typeSize.isAccessibilitySize { return [GridItem(.flexible())] }
        return [GridItem(.adaptive(minimum: Metrics.glazeCard), spacing: Metrics.medium)]
    }

    private func card(_ glaze: Glaze) -> some View {
        let isOpen = keeper.progress.isGlazeOpen(glaze.id)
        let isUsed = keeper.progress.glaze == glaze.id
        return VStack(spacing: Metrics.small) {
            ZStack {
                ClayTile(clay: Palette.oat)
                ClayLetter(quarter: 0, clay: glaze.clay)
                    .saturation(isOpen ? 1 : 0.15)
                    .opacity(isOpen ? 1 : 0.6)
            }
            .aspectRatio(1, contentMode: .fit)
            .frame(maxHeight: Metrics.hero)
            .padding(.bottom, Metrics.edge)
            Text(glaze.name)
                .font(.system(.headline, design: .serif, weight: .bold))
                .foregroundStyle(Palette.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
            Button {
                feel.tap()
                keeper.pickGlaze(glaze.id)
            } label: {
                if isUsed {
                    Label("In use", systemImage: "checkmark")
                } else if isOpen {
                    Text("Use")
                } else {
                    Label("\(glaze.opensAt) stars", systemImage: "lock.fill")
                }
            }
            .buttonStyle(ClayButtonStyle(
                clay: isUsed ? glaze.clay : Palette.oat,
                ink: isUsed ? Palette.cream : Palette.ink
            ))
            .disabled(!isOpen || isUsed)
            .accessibilityIdentifier("glaze-\(glaze.id)")
        }
        .frame(maxWidth: .infinity)
        .padding(Metrics.medium)
        .background(RoundedRectangle(cornerRadius: Metrics.large, style: .continuous).fill(Palette.card.opacity(0.7)))
        .accessibilityElement(children: .contain)
    }
}

#Preview {
    let environment = AppEnvironment.preview()
    GlazesView()
        .environment(environment.keeper)
        .environment(environment.router)
        .environment(environment.feel)
}
