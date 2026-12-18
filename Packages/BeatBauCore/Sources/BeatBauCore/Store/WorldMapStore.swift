import AvatarKit
import Foundation
import Observation
import WorldKit

/// The map of one world (F21): its path of stops and the finale, where each stands, and how awake
/// the world is. Reads the shared `QuestBook`, so a stop passed or the champion beaten shows the
/// moment the battle records it. Opening a step's battle is the composition root's job: the map
/// only says which battle a step opens, and only for a step that is open or passed.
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

    public let world: WorldScript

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

    /// How awake the world is: its backdrop on the map.
    public var layers: WorldLayers {
        path.layers(of: world, progress: book.progress)
    }

    /// The champion's dancer and colour, for the finale's stone.
    public var championAvatar: AvatarID {
        world.champion.avatar
    }

    public var championSkin: SkinID {
        world.champion.wornSkin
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
