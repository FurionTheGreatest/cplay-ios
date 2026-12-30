import SwiftUI

struct ShelvesView: View {
    @Environment(ProgressKeeper.self) private var keeper
    @Environment(Router.self) private var router
    @Environment(Feel.self) private var feel

    var body: some View {
        ZStack {
            StudioBackground()
            ScrollView {
                VStack(alignment: .leading, spacing: Metrics.large) {
                    ScreenHeader(title: "Shelves", onBack: { router.back() }, trailing: {
                        Label("\(keeper.progress.total)", systemImage: "star.fill")
                            .font(.system(.headline, design: .rounded, weight: .bold))
                            .foregroundStyle(Palette.terracotta.top)
                            .accessibilityLabel("\(keeper.progress.total) of \(Shelves.count * Shelves.maxStars) stars")
                    })
                    ForEach(ShelfInfo.all) { shelf in
                        section(shelf)
                    }
                }
                .padding(Metrics.large)
                .frame(maxWidth: Metrics.column * 1.6)
                .frame(maxWidth: .infinity)
            }
        }
        .toolbar(.hidden, for: .navigationBar)
    }

    private func section(_ shelf: ShelfInfo) -> some View {
        let isOpen = keeper.progress.isShelfOpen(shelf.id)
        return VStack(alignment: .leading, spacing: Metrics.medium) {
            HStack(spacing: Metrics.small) {
                Circle().fill(shelf.clay.top).frame(width: Metrics.medium, height: Metrics.medium)
                Text(shelf.title)
                    .font(.system(.title3, design: .serif, weight: .bold))
                    .foregroundStyle(Palette.ink)
                    .accessibilityAddTraits(.isHeader)
            }
            if isOpen {
                ForEach(shelf.notes.indices, id: \.self) { index in
                    Text(shelf.notes[index])
                        .font(.system(.subheadline, design: .rounded))
                        .foregroundStyle(Palette.inkSoft)
                }
            } else {
                Label("Opens at \(Shelves.opensAt[shelf.id]) stars", systemImage: "lock.fill")
                    .font(.system(.subheadline, design: .rounded, weight: .semibold))
                    .foregroundStyle(Palette.inkSoft)
            }
            LazyVGrid(
                columns: [GridItem(.adaptive(minimum: Metrics.shelfTile), spacing: Metrics.small)],
                spacing: Metrics.small
            ) {
                ForEach(0 ..< Shelves.size, id: \.self) { slot in
                    boardButton(shelf.id * Shelves.size + slot)
                }
            }
        }
        .padding(Metrics.regular)
        .background(RoundedRectangle(cornerRadius: Metrics.large, style: .continuous).fill(Palette.card.opacity(0.7)))
        .opacity(isOpen ? 1 : 0.7)
    }

    private func boardButton(_ index: Int) -> some View {
        let isOpen = keeper.progress.isBoardOpen(index)
        let stars = keeper.progress.stars[index]
        return Button {
            feel.tap()
            router.open(.board(.shelf(index)))
        } label: {
            VStack(spacing: Metrics.hair) {
                ZStack {
                    ClayTile(clay: stars > 0 ? Palette.butter : Palette.oat)
                    if isOpen {
                        Text("\(index + 1)")
                            .font(.system(.title3, design: .rounded, weight: .heavy))
                            .foregroundStyle(Palette.eye)
                    } else {
                        Image(systemName: "lock.fill").foregroundStyle(Palette.inkSoft)
                    }
                }
                .aspectRatio(1, contentMode: .fit)
                StarsRow(earned: stars)
            }
        }
        .buttonStyle(.plain)
        .disabled(!isOpen)
        .opacity(isOpen ? 1 : 0.55)
        .accessibilityLabel(label(index, isOpen: isOpen, stars: stars))
        .accessibilityIdentifier("board-\(index + 1)")
    }

    private func label(_ index: Int, isOpen: Bool, stars: Int) -> Text {
        isOpen ? Text("Board \(index + 1), stars: \(stars)") : Text("Board \(index + 1), locked")
    }
}

#Preview {
    let environment = AppEnvironment.preview()
    ShelvesView()
        .environment(environment.keeper)
        .environment(environment.router)
        .environment(environment.feel)
}
