import Foundation

/// The web game uses the same pot coordinates and timings in src/game.ts.
/// Expressing positions in pot spacings keeps a round intact through rotation and resizing.
public struct ClausyGameEngine: Sendable {
    public struct Plant: Sendable {
        public fileprivate(set) var growth = 0.0
        public fileprivate(set) var bloomedAt = Double.infinity
    }

    public static let potCount = 6
    public static let middle = Double(potCount - 1) / 2
    public static let fallTime = 0.46
    private static let growTime = 2.1

    public private(set) var time = 0.0
    public private(set) var cloud = middle
    public private(set) var destination = middle
    public private(set) var selected: Int?
    public private(set) var watering = 0.0
    public private(set) var plants = Array(repeating: Plant(), count: potCount)
    public private(set) var blooms = 0

    public var gameWon: Bool { blooms == Self.potCount }

    public init() {}

    public mutating func aim(at position: Double, dragging: Bool = false) {
        guard !gameWon, position.isFinite else { return }
        let lane = min(max(0, position), Double(Self.potCount - 1))
        let next = Int(lane.rounded())
        if selected != next { watering = 0 }
        selected = next
        destination = dragging ? lane : Double(next)
    }

    /// Ease toward the target independently of display refresh rate. The first drops
    /// need time to reach the sprout. Only the rest of that frame counts as watering.
    public mutating func advance(by seconds: TimeInterval) {
        let delta = min(max(0, seconds), 0.05)
        time += delta
        cloud += (destination - cloud) * (1 - exp(-15 * delta))
        guard let selected, !gameWon, plants[selected].growth < 1 else { return }
        watering += delta
        let wet = max(0, min(delta, watering - Self.fallTime))
        plants[selected].growth += wet / Self.growTime
        if plants[selected].growth >= 1 - 1e-9 {
            plants[selected].growth = 1
            plants[selected].bloomedAt = time
            blooms += 1
            if gameWon { destination = Self.middle }
        }
    }
}
