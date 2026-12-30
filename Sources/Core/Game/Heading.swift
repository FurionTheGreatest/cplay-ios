enum Heading: Int, CaseIterable, Sendable {
    case up, right, down, left

    var deltaX: Int {
        switch self {
        case .right: 1
        case .left: -1
        case .up, .down: 0
        }
    }

    var deltaY: Int {
        switch self {
        case .down: 1
        case .up: -1
        case .left, .right: 0
        }
    }
}
