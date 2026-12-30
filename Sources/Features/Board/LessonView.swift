import SwiftUI

struct LessonView: View {
    private static let swipe: CGFloat = 18

    let glaze: Clay
    let isCalm: Bool
    let hasHaptics: Bool
    let onFinish: () -> Void

    @State private var model: LessonViewModel
    @FocusState private var isFocused: Bool

    init(
        lesson: Lesson,
        sound: any SoundPlaying,
        glaze: Clay,
        isCalm: Bool,
        hasHaptics: Bool,
        onFinish: @escaping () -> Void
    ) {
        self.glaze = glaze
        self.isCalm = isCalm
        self.hasHaptics = hasHaptics
        self.onFinish = onFinish
        _model = State(initialValue: LessonViewModel(lesson: lesson, sound: sound))
    }

    var body: some View {
        VStack(spacing: Metrics.regular) {
            VStack(spacing: Metrics.hair) {
                Text("New on this board")
                    .font(.system(.caption, design: .rounded, weight: .bold))
                    .textCase(.uppercase)
                    .foregroundStyle(Palette.terracotta.top)
                Text(model.lesson.title)
                    .font(.system(.title2, design: .serif, weight: .bold))
                    .foregroundStyle(Palette.ink)
                    .multilineTextAlignment(.center)
                    .accessibilityAddTraits(.isHeader)
            }
            if let board = model.board { grid(board) }
            ZStack {
                ForEach(Array(lines.enumerated()), id: \.offset) { _, line in
                    caption(line).hidden().accessibilityHidden(true)
                }
                caption(text)
                    .id(model.index)
                    .transition(.opacity)
                    .accessibilityIdentifier("lesson-text")
            }
            actions
        }
        .frame(maxWidth: .infinity)
        .padding(Metrics.large)
        .frame(maxWidth: Metrics.panel)
        .background(RoundedRectangle(cornerRadius: Metrics.large, style: .continuous).fill(Palette.card))
        .background(
            RoundedRectangle(cornerRadius: Metrics.large, style: .continuous)
                .fill(Palette.oat.edge)
                .offset(y: Metrics.edge)
        )
        .padding(Metrics.large)
        .animation(.spring(duration: 0.3, bounce: 0.2), value: model.index)
        .sensoryFeedback(trigger: model.turn) { _, turn in
            guard hasHaptics else { return nil }
            return turn.moved ? .impact(weight: .light) : .error
        }
        .onChange(of: model.index) { AccessibilityNotification.Announcement(text).post() }
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("lesson")
    }

    private var text: String {
        String(localized: model.step?.text ?? model.lesson.done)
    }

    private func grid(_ board: Board) -> some View {
        let narrator = BoardNarrator(board: board, pose: model.pose)
        return BoardGrid(
            board: board,
            pose: model.pose,
            spin: model.spin,
            turn: model.turn,
            flash: model.flash,
            hint: model.step?.heading,
            glaze: glaze,
            isCalm: isCalm
        )
        .frame(maxHeight: Metrics.hero)
        .padding(.horizontal, Metrics.regular)
        .contentShape(Rectangle())
        .gesture(DragGesture(minimumDistance: LessonView.swipe).onEnded { value in
            model.roll(heading(for: value.translation))
        })
        .focusable()
        .focused($isFocused)
        .focusEffectDisabled()
        .onKeyPress(.upArrow) { key(.up) }
        .onKeyPress(.rightArrow) { key(.right) }
        .onKeyPress(.downArrow) { key(.down) }
        .onKeyPress(.leftArrow) { key(.left) }
        .onAppear { isFocused = true }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(narrator.summary)
        .accessibilityValue(narrator.surroundings)
    }

    private var lines: [String] {
        (model.lesson.steps.map(\.text) + [model.lesson.done]).map { String(localized: $0) }
    }

    private func caption(_ line: String) -> some View {
        Text(line)
            .font(.system(.body, design: .rounded, weight: .medium))
            .foregroundStyle(Palette.ink)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)
    }

    private var actions: some View {
        ZStack {
            VStack(spacing: Metrics.regular) {
                DPad(prefix: "lesson-", onRoll: { model.roll($0) })
                Button("Skip the lesson") { onFinish() }
                    .font(.system(.subheadline, design: .rounded, weight: .semibold))
                    .foregroundStyle(Palette.inkSoft)
                    .frame(minHeight: Metrics.tap)
                    .accessibilityIdentifier("lesson-skip")
            }
            .opacity(model.isDone ? 0 : 1)
            .disabled(model.isDone)
            .accessibilityHidden(model.isDone)
            if model.isDone {
                Button("Got it") { onFinish() }
                    .buttonStyle(.chip(Palette.terracotta, ink: Palette.cream))
                    .accessibilityIdentifier("lesson-done")
            }
        }
    }

    private func key(_ heading: Heading) -> KeyPress.Result {
        model.roll(heading)
        return .handled
    }

    private func heading(for translation: CGSize) -> Heading {
        if abs(translation.width) > abs(translation.height) {
            return translation.width > 0 ? .right : .left
        }
        return translation.height > 0 ? .down : .up
    }
}

#Preview {
    LessonView(
        lesson: .gate,
        sound: SilentSound(),
        glaze: Palette.terracotta,
        isCalm: true,
        hasHaptics: false,
        onFinish: {}
    )
    .background(Palette.back)
}
