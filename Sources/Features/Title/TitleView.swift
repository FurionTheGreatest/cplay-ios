import SwiftUI

struct TitleView: View {
    private static let rollPause = Duration.milliseconds(1700)

    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(ProgressKeeper.self) private var keeper
    @Environment(Router.self) private var router
    @Environment(Feel.self) private var feel
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var quarter = 0.0

    let today: Int

    var body: some View {
        ZStack {
            StudioBackground()
            ScrollView {
                VStack(spacing: Metrics.large) {
                    hero
                    menu
                    HowToPlayView(isCalm: isCalm)
                }
                .padding(Metrics.large)
                .frame(maxWidth: Metrics.column)
                .frame(maxWidth: .infinity)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .toolbar(.hidden, for: .navigationBar)
        .task(id: isCalm) {
            guard !isCalm else { return }
            while !Task.isCancelled {
                try? await Task.sleep(for: TitleView.rollPause)
                withAnimation(.spring(duration: 0.5, bounce: 0.45)) { quarter += 1 }
            }
        }
    }

    private var isCalm: Bool { reduceMotion || keeper.progress.calm }

    private var hero: some View {
        VStack(spacing: Metrics.small) {
            ZStack {
                ClayTile(clay: Palette.oat)
                ClayLetter(quarter: quarter, clay: Glaze.clay(at: keeper.progress.glaze))
            }
            .frame(width: Metrics.hero, height: Metrics.hero)
            Text("Cplay")
                .font(.system(.largeTitle, design: .serif, weight: .black))
                .foregroundStyle(Palette.ink)
                .accessibilityAddTraits(.isHeader)
            Text("Every step turns the letter")
                .font(.system(.title3, design: .rounded))
                .foregroundStyle(Palette.inkSoft)
                .multilineTextAlignment(.center)
            Label("\(keeper.progress.total) of \(Shelves.count * Shelves.maxStars) stars", systemImage: "star.fill")
                .font(.system(.subheadline, design: .rounded, weight: .semibold))
                .foregroundStyle(Palette.terracotta.top)
                .padding(.top, Metrics.hair)
        }
    }

    private var menu: some View {
        VStack(spacing: Metrics.medium) {
            Button("Play") { open(.shelves) }
                .buttonStyle(.clay)
                .accessibilityIdentifier("play")
            Button { open(.board(.daily)) } label: { dailyLabel }
                .buttonStyle(ClayButtonStyle(clay: Palette.teal))
                .accessibilityIdentifier("daily")
            let row = typeSize.isAccessibilitySize
                ? AnyLayout(VStackLayout(spacing: Metrics.medium))
                : AnyLayout(HStackLayout(spacing: Metrics.medium))
            row {
                Button("Glazes", systemImage: "paintpalette.fill") { open(.glazes) }
                    .accessibilityIdentifier("glazes")
                Button("Settings", systemImage: "gearshape.fill") { open(.settings) }
                    .accessibilityIdentifier("settings")
            }
            .buttonStyle(.oat)
        }
    }

    private var dailyLabel: some View {
        VStack(spacing: Metrics.hair / 2) {
            if keeper.progress.dailyDay == today {
                Text("Fired today")
            } else {
                Text("Daily board")
            }
            if keeper.progress.streak > 0, keeper.progress.dailyDay >= today - 1 {
                Text("^[\(keeper.progress.streak) day](inflect: true) in a row")
                    .font(.system(.footnote, design: .rounded, weight: .semibold))
            }
        }
    }

    private func open(_ route: Route) {
        feel.tap()
        router.open(route)
    }
}

#Preview {
    let environment = AppEnvironment.preview()
    TitleView(today: 0)
        .environment(environment.keeper)
        .environment(environment.router)
        .environment(environment.feel)
}
