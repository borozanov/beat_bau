import AvatarKit
import Foundation
import Observation
import WorldKit

/// The map of one world at a time (F21): its path of stops and the finale, where each stands, and
/// how the world looks (whole once open, D20); its Show beside the path (F24); and the way on to the next world once
/// its champion is beaten, and back to the one before. Reads the shared `QuestBook`, so a stop passed or the champion beaten shows
/// the moment the battle records it. Opening a step's battle is the composition root's job: the
/// map only says which battle a step opens, and only for a step that is open or passed.
@MainActor
@Observable
public final class WorldMapStore {
    /// A step on the path, as the map shows it.
    public struct Step: Identifiable, Equatable, Sendable {
        public enum Kind: Equatable, Sendable {
            /// Rebuild the champion's phrase.
            case copy
            /// Drum along while the champion dances.
            case groove
            /// The Dance-Off against the champion.
            case finale
        }

        public let id: WorldStep
        public let kind: Kind
        public let state: StepState
        /// The step to play now: the first open one not passed yet.
        public let isNext: Bool
    }

    /// The world the map shows now.
    public private(set) var world: WorldScript

    @ObservationIgnored private let path: WorldPath
    @ObservationIgnored private let book: QuestBook

    public init(world: WorldScript, path: WorldPath = .alpha, book: QuestBook) {
        self.world = world
        self.path = path
        self.book = book
    }

    /// The path in order, every stop then the finale.
    public var steps: [Step] {
        let progress = book.progress
        let next = path.nextStep(in: world, progress: progress)
        return world.steps.map { step in
            Step(
                id: step,
                kind: kind(of: step),
                state: path.state(of: step, in: world, progress: progress),
                isNext: step == next
            )
        }
    }

    /// Where the world's Show stands (F24), the stone beside the path: open from the start, passed
    /// once danced; `nil` for a world without a Show.
    public var showState: StepState? {
        path.showState(in: world, progress: book.progress)
    }

    /// The visit the Show's stone opens; `nil` while the world has no open Show.
    public func showVisit() -> ShowVisit? {
        path.showVisit(in: world, progress: book.progress)
    }

    /// The world's backdrop on the map: whole, since a map only shows an open world (D20).
    public var layers: WorldLayers {
        layers(of: world)
    }

    /// How another world on the path looks: the picture on the way to it, grey while it isn't open.
    public func layers(of other: WorldScript) -> WorldLayers {
        path.layers(of: other, progress: book.progress)
    }

    /// The champion's dancer and colour, for the finale's stone.
    public var championAvatar: AvatarID {
        world.champion.avatar
    }

    public var championSkin: SkinID {
        world.champion.wornSkin
    }

    /// The world before this one, to walk back to; `nil` in the first world.
    public var previousWorld: WorldScript? {
        path.world(before: world.world)
    }

    /// The world after this one; `nil` in the last. It shows from the start, and opens once this
    /// world's champion is beaten.
    public var nextWorld: WorldScript? {
        path.world(after: world.world)
    }

    public var isNextWorldOpen: Bool {
        guard let next = nextWorld else { return false }
        return path.isOpen(next.world, in: book.progress)
    }

    /// Shows the world before this one. Ignored in the first world.
    public func goToPreviousWorld() {
        guard let previous = previousWorld else { return }
        world = previous
    }

    /// Shows the next world. Ignored in the last world, and while the next world is closed.
    public func goToNextWorld() {
        guard let next = nextWorld, isNextWorldOpen else { return }
        world = next
    }

    /// The battle a step opens, or `nil` while the step is closed.
    public func battle(for step: WorldStep) -> WorldBattle? {
        path.battle(for: step, in: world, progress: book.progress)
    }

    private func kind(of step: WorldStep) -> Step.Kind {
        guard case let .stop(id) = step, let stop = world.stop(id) else { return .finale }
        switch stop.round.kind {
        case .copy: return .copy
        case .groove: return .groove
        }
    }
}
