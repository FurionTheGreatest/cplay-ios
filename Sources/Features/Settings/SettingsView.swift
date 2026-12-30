import SwiftUI

struct SettingsView: View {
    @Environment(ProgressKeeper.self) private var keeper
    @Environment(Router.self) private var router
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        ZStack {
            StudioBackground()
            ScrollView {
                VStack(alignment: .leading, spacing: Metrics.regular) {
                    ScreenHeader(title: "Settings", onBack: { router.back() }, trailing: { EmptyView() })
                    row("Sound", symbol: "speaker.wave.2.fill", id: "sound", isOn: sound)
                    row("Haptics", symbol: "iphone.radiowaves.left.and.right", id: "haptics", isOn: haptics)
                    row(
                        "Reduce motion", symbol: "tortoise.fill", id: "calm",
                        note: "Calmer screens without shaking or bursts",
                        isOn: calm
                    )
                    Text("Your stars and glazes stay on this device")
                        .font(.system(.footnote, design: .rounded))
                        .foregroundStyle(Palette.inkSoft)
                    Text("Version \(version)")
                        .font(.system(.footnote, design: .rounded))
                        .foregroundStyle(Palette.inkSoft)
                }
                .padding(Metrics.large)
                .frame(maxWidth: Metrics.column)
                .frame(maxWidth: .infinity)
            }
        }
        .toolbar(.hidden, for: .navigationBar)
    }

    private var version: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? ""
    }

    private var sound: Binding<Bool> {
        let keeper = keeper
        return Binding(get: { keeper.progress.sound }, set: { keeper.setSound($0) })
    }

    private var haptics: Binding<Bool> {
        let keeper = keeper
        return Binding(get: { keeper.progress.haptics }, set: { keeper.setHaptics($0) })
    }

    private var calm: Binding<Bool> {
        let keeper = keeper
        return Binding(get: { keeper.progress.calm }, set: { keeper.setCalm($0) })
    }

    private func row(
        _ title: LocalizedStringKey,
        symbol: String,
        id: String,
        note: LocalizedStringKey? = nil,
        isOn: Binding<Bool>
    ) -> some View {
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Metrics.small))
            : AnyLayout(HStackLayout(spacing: Metrics.small))
        return layout {
            Label {
                VStack(alignment: .leading, spacing: Metrics.hair / 2) {
                    Text(title)
                        .font(.system(.headline, design: .rounded, weight: .semibold))
                        .foregroundStyle(Palette.ink)
                    if let note {
                        Text(note)
                            .font(.system(.footnote, design: .rounded))
                            .foregroundStyle(Palette.inkSoft)
                    }
                }
            } icon: {
                Image(systemName: symbol).foregroundStyle(Palette.terracotta.top)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityHidden(true)
            Toggle(title, isOn: isOn)
                .labelsHidden()
                .accessibilityHint(note.map { Text($0) } ?? Text(verbatim: ""))
                .accessibilityIdentifier(id)
        }
        .tint(Palette.terracotta.top)
        .padding(Metrics.regular)
        .frame(minHeight: Metrics.tap)
        .background(RoundedRectangle(cornerRadius: Metrics.corner, style: .continuous).fill(Palette.card))
    }
}

#Preview {
    let environment = AppEnvironment.preview()
    SettingsView()
        .environment(environment.keeper)
        .environment(environment.router)
}
