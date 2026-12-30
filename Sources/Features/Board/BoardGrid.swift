import SwiftUI

struct BoardGrid: View {
    private static let squash = 0.1
    private static let shake = 0.1
    private static let stagger = 0.012
    private static let pulse = 0.14

    let board: Board
    let pose: Pose
    let spin: Int
    let turn: Turn
    let flash: Flash
    let hint: Heading?
    let glaze: Clay
    let isCalm: Bool

    @State private var hasAppeared = false

    var body: some View {
        GeometryReader { proxy in
            let side = min(proxy.size.width / CGFloat(board.cols), proxy.size.height / CGFloat(board.rows))
            ZStack {
                ForEach(board.ground.indices, id: \.self) { cell in
                    TileView(kind: kind(of: cell), hasBead: hasBead(cell), isCalm: isCalm)
                        .frame(width: side, height: side)
                        .phaseAnimator([0.0, 1.0, 0.0], trigger: flash.id) { view, phase in
                            view.scaleEffect(1 + pulseAmount(cell) * phase)
                        } animation: { _ in
                            .spring(duration: 0.18, bounce: 0.5)
                        }
                        .scaleEffect(hasAppeared ? 1 : 0.2)
                        .opacity(hasAppeared ? 1 : 0)
                        .animation(appearAnimation(cell), value: hasAppeared)
                        .position(centre(of: cell, side: side))
                }
                if let hint {
                    Image(systemName: "arrowshape.up.fill")
                        .resizable()
                        .scaledToFit()
                        .frame(width: side * 0.3)
                        .foregroundStyle(Palette.gold)
                        .rotationEffect(.degrees(Double(hint.rawValue) * ClayArc.quarterDegrees))
                        .position(centre(of: pose.cell, side: side, shifted: hint, by: 0.62))
                        .transition(.scale.combined(with: .opacity))
                        .accessibilityHidden(true)
                }
                letter(side: side)
            }
            .animation(moveAnimation, value: pose)
            .animation(moveAnimation, value: spin)
            .animation(moveAnimation, value: hint)
        }
        .aspectRatio(CGFloat(board.cols) / CGFloat(board.rows), contentMode: .fit)
        .onAppear { hasAppeared = true }
    }

    private var moveAnimation: Animation {
        isCalm ? .easeInOut(duration: 0.16) : .spring(duration: 0.3, bounce: 0.32)
    }

    private func appearAnimation(_ cell: Int) -> Animation? {
        isCalm ? nil : .spring(duration: 0.4, bounce: 0.4).delay(Double(cell) * BoardGrid.stagger)
    }

    private func letter(side: CGFloat) -> some View {
        ClayLetter(quarter: Double(spin), clay: glaze)
            .frame(width: side, height: side)
            .phaseAnimator([0.0, 1.0, 0.0], trigger: turn.id) { view, phase in
                view
                    .scaleEffect(
                        x: 1 + squashAmount * phase,
                        y: 1 - squashAmount * phase,
                        anchor: .bottom
                    )
                    .offset(
                        x: CGFloat(shakeAmount * phase) * side * CGFloat(turn.heading?.deltaX ?? 0),
                        y: CGFloat(shakeAmount * phase) * side * CGFloat(turn.heading?.deltaY ?? 0)
                    )
            } animation: { _ in
                .spring(duration: 0.14, bounce: 0.5)
            }
            .position(centre(of: pose.cell, side: side))
    }

    private func pulseAmount(_ cell: Int) -> Double {
        guard !isCalm, cell == flash.cell else { return 0 }
        return flash.isRefusal ? -BoardGrid.pulse : BoardGrid.pulse
    }

    private var squashAmount: Double {
        isCalm || !turn.moved ? 0 : BoardGrid.squash
    }

    private var shakeAmount: Double {
        isCalm || turn.moved ? 0 : BoardGrid.shake
    }

    private func centre(
        of cell: Int,
        side: CGFloat,
        shifted heading: Heading? = nil,
        by amount: CGFloat = 0
    ) -> CGPoint {
        CGPoint(
            x: (CGFloat(cell % board.cols) + 0.5 + CGFloat(heading?.deltaX ?? 0) * amount) * side,
            y: (CGFloat(cell / board.cols) + 0.5 + CGFloat(heading?.deltaY ?? 0) * amount) * side
        )
    }

    private func hasBead(_ cell: Int) -> Bool {
        board.beadAt[cell].map { pose.beads & (1 << $0) == 0 } ?? false
    }

    private func fits(_ cell: Int) -> Bool {
        board.shape[cell] == board.nextFacing(after: pose)
    }

    private func kind(of cell: Int) -> TileKind {
        switch board.ground[cell] {
        case .void: .empty
        case .floor: cell == pose.wet ? .wet : .floor
        case .glaze: .glaze
        case .wheel: cell == pose.wet ? .wet : .wheel
        case .dry: board.dryAt[cell].map { pose.gone & (1 << $0) != 0 } == true ? .empty : .dry
        case .gate: .gate(board.shape[cell] ?? 0, isOpen: fits(cell))
        case .kiln: .kiln(board.shape[cell] ?? 0, isOpen: pose.beads == board.allBeads && fits(cell))
        }
    }
}

#Preview {
    if let board = try? Board(code: Shelves.codes[25]) {
        BoardGrid(
            board: board,
            pose: board.start,
            spin: board.start.facing,
            turn: Turn(),
            flash: Flash(),
            hint: .up,
            glaze: Palette.terracotta,
            isCalm: true
        )
        .padding(Metrics.large)
        .background(Palette.back)
    }
}
