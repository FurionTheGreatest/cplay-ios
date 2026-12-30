struct Step: Equatable, Sendable {
    let from: Pose
    let to: Pose
    let path: [Int]
    let spun: Bool
    let tookBead: Bool
    let crumbled: Int?
}
