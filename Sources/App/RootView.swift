import SwiftUI

struct RootView: View {
    let environment: AppEnvironment

    var body: some View {
        @Bindable var router = environment.router
        NavigationStack(path: $router.path) {
            TitleView(today: environment.clock.today())
                .fittedToWindow()
                .navigationDestination(for: Route.self) { destination($0).fittedToWindow() }
        }
        .environment(environment.keeper)
        .environment(environment.router)
        .environment(environment.feel)
        .tint(Palette.terracotta.top)
    }

    @ViewBuilder
    private func destination(_ route: Route) -> some View {
        switch route {
        case .shelves:
            ShelvesView()
        case let .board(level):
            BoardView(
                level: level,
                keeper: environment.keeper,
                solver: environment.solver,
                sound: environment.sound,
                clock: environment.clock
            )
            .id(level)
        case .glazes:
            GlazesView()
        case .settings:
            SettingsView()
        }
    }
}

#Preview {
    RootView(environment: .preview())
}
