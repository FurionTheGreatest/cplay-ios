import SwiftUI

struct BoardView: View {
    private static let swipe: CGFloat = 18

    @Environment(ProgressKeeper.self) private var keeper
    @Environment(Router.self) private var router
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var model: BoardViewModel
    @FocusState private var isFocused: Bool
    private let sound: any SoundPlaying

    init(level: Level, keeper: ProgressKeeper, solver: any Solving, sound: any SoundPlaying, clock: any DayProviding) {
        self.sound = sound
        _model = State(initialValue: BoardViewModel(
            level: level, keeper: keeper, solver: solver, sound: sound, clock: clock
        ))
    }

    var body: some View {
        ZStack {
            StudioBackground()
            content.accessibilityHidden(isCovered)
            overlay
        }
        .toolbar(.hidden, for: .navigationBar)
        .task { await model.start() }
        .onDisappear { model.leave() }
        .sensoryFeedback(trigger: model.turn) { _, turn in
            guard keeper.progress.haptics else { return nil }
            return turn.moved ? .impact(weight: .light) : .error
        }
        .sensoryFeedback(trigger: model.phase) { _, phase in
            keeper.progress.haptics && phase == .won ? .success : nil
        }
        .animation(.spring(duration: 0.35, bounce: 0.3), value: model.phase)
        .animation(.spring(duration: 0.35, bounce: 0.3), value: model.isPaused)
        .animation(.spring(duration: 0.35, bounce: 0.3), value: model.lesson?.kind)
        .animation(.spring(duration: 0.35, bounce: 0.3), value: model.isReplaying)
    }

    private var isCalm: Bool { reduceMotion || keeper.progress.calm }

    private var isCovered: Bool {
        model.lesson != nil || model.isPaused || (model.phase == .won && !model.isReplaying)
    }

    @ViewBuilder
    private var content: some View {
        switch model.phase {
        case .forging:
            VStack(spacing: Metrics.regular) {
                ProgressView().controlSize(.large).tint(Palette.terracotta.top)
                Text("Shaping today's board")
                    .font(.system(.headline, design: .rounded))
                    .foregroundStyle(Palette.ink)
            }
        case .failed:
            ContentUnavailableView {
                Label("This board could not be opened", systemImage: "exclamationmark.triangle")
            } description: {
                Text("Go back and pick another board.")
            } actions: {
                Button("Back") { router.back() }.buttonStyle(.chip(Palette.terracotta, ink: Palette.cream))
            }
        case .playing, .stuck, .won:
            if let board = model.board { table(board) }
        }
    }

    private func table(_ board: Board) -> some View {
        GeometryReader { proxy in
            if proxy.size.width > proxy.size.height {
                HStack(spacing: Metrics.large) {
                    grid(board)
                    VStack(spacing: Metrics.large) {
                        header(board)
                        Spacer(minLength: 0)
                        controls
                    }
                    .frame(width: min(Metrics.panel, proxy.size.width * 0.4))
                }
                .padding(Metrics.regular)
            } else {
                VStack(spacing: Metrics.regular) {
                    header(board)
                    grid(board).frame(maxHeight: .infinity)
                    controls
                }
                .padding(Metrics.regular)
                .frame(maxWidth: Metrics.column + Metrics.huge)
                .frame(maxWidth: .infinity)
            }
        }
    }

    private func header(_ board: Board) -> some View {
        VStack(alignment: .leading, spacing: Metrics.small) {
            HStack(spacing: Metrics.medium) {
                Button {
                    model.pause(true)
                } label: {
                    Image(systemName: "pause.fill")
                }
                .buttonStyle(.chip())
                .accessibilityLabel("Pause")
                .accessibilityIdentifier("pause")
                title
                Spacer(minLength: 0)
            }
            BoardStats(
                moves: model.moves,
                par: board.par,
                best: model.bestMoves,
                beads: model.pose.beads.nonzeroBitCount,
                allBeads: board.allBeads.nonzeroBitCount
            )
            if let refusal = model.refusal,
               let text = BoardNarrator(board: board, pose: model.pose).text(for: refusal) {
                NoticeCard(text: text)
                    .transition(.scale(scale: 0.9).combined(with: .opacity))
                    .accessibilityIdentifier("notice")
                    .onAppear { AccessibilityNotification.Announcement(text).post() }
            }
        }
        .animation(.spring(duration: 0.35, bounce: 0.2), value: model.refusal)
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }

    private var title: some View {
        Group {
            if case let .shelf(index) = model.level {
                Text("Board \(index + 1)")
            } else {
                Text("Daily board")
            }
        }
        .font(.system(.title2, design: .serif, weight: .bold))
        .foregroundStyle(Palette.ink)
        .lineLimit(1)
        .minimumScaleFactor(0.5)
        .accessibilityAddTraits(.isHeader)
    }

    private func grid(_ board: Board) -> some View {
        let narrator = BoardNarrator(board: board, pose: model.pose)
        return BoardGrid(
            board: board,
            pose: model.pose,
            spin: model.spin,
            turn: model.turn,
            flash: model.flash,
            hint: model.hint,
            glaze: Glaze.clay(at: keeper.progress.glaze),
            isCalm: isCalm
        )
        .contentShape(Rectangle())
        .gesture(DragGesture(minimumDistance: BoardView.swipe).onEnded { value in
            if let heading = heading(for: value.translation) { model.roll(heading) }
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
        .accessibilityIdentifier("board")
        .accessibilityAction(named: "Roll up") { model.roll(.up) }
        .accessibilityAction(named: "Roll right") { model.roll(.right) }
        .accessibilityAction(named: "Roll down") { model.roll(.down) }
        .accessibilityAction(named: "Roll left") { model.roll(.left) }
    }

    private var controls: some View {
        BoardControls(
            hints: keeper.progress.hints,
            canUndo: model.canUndo,
            canHint: model.canHint,
            isStuck: model.phase == .stuck,
            onUndo: { model.undo() },
            onHint: { model.askHint() },
            onRestart: { model.restart() },
            onRoll: { model.roll($0) }
        )
    }

    @ViewBuilder
    private var overlay: some View {
        if let lesson = model.lesson, model.phase == .playing {
            Palette.veil.ignoresSafeArea().transition(.opacity)
            lessonCard(lesson)
        } else if model.isPaused {
            Palette.veil.ignoresSafeArea().transition(.opacity)
            fitted {
                PauseCard(
                    onResume: { model.pause(false) },
                    onRestart: { model.restart() },
                    onLeave: { router.back() }
                )
            }
            .transition(.scale(scale: 0.85).combined(with: .opacity))
        } else if model.phase == .won, !model.isReplaying, let board = model.board {
            Palette.veil.ignoresSafeArea().transition(.opacity)
            fitted {
                ResultCard(summary: summary(board), onChoice: { choose($0) })
            }
            .transition(.scale(scale: 0.85).combined(with: .opacity))
        }
    }

    private func fitted(@ViewBuilder _ card: () -> some View) -> some View {
        let content = card()
        return ViewThatFits(in: .vertical) {
            content
            ScrollView { content }
        }
        .accessibilityAddTraits(.isModal)
    }

    private func summary(_ board: Board) -> ResultCard.Summary {
        ResultCard.Summary(
            stars: model.stars,
            shownStars: model.shownStars,
            moves: model.moves,
            par: board.par,
            gotHint: model.gotHint,
            isRecord: model.isRecord,
            isDaily: model.level == .daily,
            streak: keeper.progress.streak,
            hasNext: model.nextLevel != nil
        )
    }

    private func choose(_ choice: ResultCard.Choice) {
        switch choice {
        case .next:
            if let next = model.nextLevel { router.swap(to: .board(next)) }
        case .replay:
            model.replay()
        case .again:
            model.restart()
        case .shelf:
            router.back()
        case .home:
            router.home()
        }
    }
}

private extension BoardView {
    func lessonCard(_ lesson: Lesson) -> some View {
        fitted {
            LessonView(
                lesson: lesson,
                sound: sound,
                glaze: Glaze.clay(at: keeper.progress.glaze),
                isCalm: isCalm,
                hasHaptics: keeper.progress.haptics,
                onFinish: { finishLesson() }
            )
        }
        .id(lesson.kind)
        .transition(.scale(scale: 0.85).combined(with: .opacity))
    }

    func finishLesson() {
        model.finishLesson()
        isFocused = true
    }

    func key(_ heading: Heading) -> KeyPress.Result {
        model.roll(heading)
        return .handled
    }

    func heading(for translation: CGSize) -> Heading? {
        if abs(translation.width) > abs(translation.height) {
            return translation.width > 0 ? .right : .left
        }
        if abs(translation.height) > abs(translation.width) {
            return translation.height > 0 ? .down : .up
        }
        return nil
    }
}

#Preview {
    let environment = AppEnvironment.preview()
    BoardView(
        level: .shelf(5),
        keeper: environment.keeper,
        solver: environment.solver,
        sound: environment.sound,
        clock: environment.clock
    )
    .environment(environment.keeper)
    .environment(environment.router)
}
