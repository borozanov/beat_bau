import Foundation
import WorldKit

/// An island on the overworld (F23, D17), by what it is.
public enum IslandID: Hashable, Sendable {
    /// The studio, the home island.
    case studio
    /// A world on the path.
    case world(WorldID)
    /// The foggy island beyond the last world.
    case fog
}

/// Where an island stands for the child (F23).
public enum IslandState: Equatable, Sendable {
    /// Can be visited: the studio always, a world once it is open on the path.
    case open
    /// A world whose champion is beaten, with the best stars of its dance-off.
    case beaten(stars: Int)
    /// Not yet: a world before its turn, and the fog always. Grey and still, nothing to tap.
    case closed
}

/// What a tap on an island opens (F23).
public enum IslandDestination: Equatable, Sendable {
    /// The studio, as it was before the overworld.
    case studio
    /// A world's map (F21).
    case world(WorldScript)
}

/// One island as the overworld shows it (F23).
public struct Island: Identifiable, Equatable, Sendable {
    public enum Kind: Equatable, Sendable {
        /// The studio, home: the free toy.
        case studio
        /// A world, with its champion.
        case world(WorldScript)
        /// Beyond the last world: faint, no face, never opens.
        case fog
    }

    public let kind: Kind
    public let state: IslandState
    /// How the island's window looks: an open world whole (D20) and one not open yet grey, the
    /// studio always whole, the fog asleep.
    public let layers: WorldLayers
    /// Where the child's dancer stands: the world they are in now.
    public let isCurrent: Bool

    public init(kind: Kind, state: IslandState, layers: WorldLayers, isCurrent: Bool) {
        self.kind = kind
        self.state = state
        self.layers = layers
        self.isCurrent = isCurrent
    }

    public var id: IslandID {
        switch kind {
        case .studio: .studio
        case let .world(script): .world(script.world)
        case .fog: .fog
        }
    }
}

/// The overworld's rules (F23, D17, `docs/worlds_plan.md` §11): pure, read from the quest progress.
/// - The islands in path order: the studio (home) first and always open, every world of the path,
///   then the fog, which never opens.
/// - A world is open, beaten or closed by the path's rules (`WorldPath`): worlds open in order.
/// - The child's dancer stands on the world they are in now (`WorldPath.currentWorld`).
/// - After a new champion's win, the path grows to the world it opened, once: until the overworld
///   shows it, that world is held back as it was, closed, with the dancer on the world before.
public struct Overworld: Equatable, Sendable {
    public let path: WorldPath

    public init(path: WorldPath) {
        self.path = path
    }

    /// The overworld of the alpha: the studio, the jungle, Ice, Candy, Clouds, then the fog.
    public static let alpha = Overworld(path: .alpha)

    /// Every island in path order. `arrival`, a world the path is still to grow to, is held back:
    /// closed, with the dancer on the world before it.
    public func islands(in progress: QuestProgress, holdingBack arrival: WorldID? = nil) -> [Island] {
        let current = currentWorld(in: progress, holdingBack: arrival)?.world
        let studio = Island(kind: .studio, state: .open, layers: .all, isCurrent: false)
        let worlds = path.worlds.map { world in
            Island(
                kind: .world(world),
                state: world.world == arrival ? .closed : state(of: world, in: progress),
                layers: path.layers(of: world, progress: progress),
                isCurrent: world.world == current
            )
        }
        let fog = Island(kind: .fog, state: .closed, layers: .asleep, isCurrent: false)
        return [studio] + worlds + [fog]
    }

    /// The world the child is in now: the first whose champion isn't beaten yet, or the last once
    /// every champion is; while `arrival` is held back, the world before it. `nil` only for a path
    /// without worlds.
    public func currentWorld(in progress: QuestProgress, holdingBack arrival: WorldID? = nil) -> WorldScript? {
        if let arrival, let before = path.world(before: arrival) {
            return before
        }
        return path.currentWorld(in: progress)
    }

    /// What a tap on an island opens: the studio, or an open world's map. `nil` for a closed world,
    /// one held back as `arrival`, the fog, and a world the path doesn't have, so such a tap does
    /// nothing.
    public func destination(
        of island: IslandID,
        in progress: QuestProgress,
        holdingBack arrival: WorldID? = nil
    ) -> IslandDestination? {
        switch island {
        case .studio:
            return .studio
        case let .world(id):
            guard let world = path.world(id), path.isOpen(id, in: progress), id != arrival else { return nil }
            return .world(world)
        case .fog:
            return nil
        }
    }

    /// The champions of the path beaten so far.
    public func championsBeaten(in progress: QuestProgress) -> Set<RivalID> {
        Set(path.champions.map(\.rival).filter(progress.hasBeaten))
    }

    /// The world a new win opened: the world after the furthest champion beaten now but not in
    /// `beatenBefore`. `nil` without a new win (a rematch counts as none), without `beatenBefore`
    /// (the overworld hasn't shown yet: nothing grows at launch), and after the last world's
    /// champion, since the fog never opens.
    public func arrival(since beatenBefore: Set<RivalID>?, in progress: QuestProgress) -> WorldScript? {
        guard let beatenBefore else { return nil }
        let newlyBeaten = championsBeaten(in: progress).subtracting(beatenBefore)
        guard let furthest = path.worlds.last(where: { newlyBeaten.contains($0.champion.rival) }) else { return nil }
        return path.world(after: furthest.world)
    }

    /// A world is closed until it is open on the path; once open, beaten when its champion is.
    private func state(of world: WorldScript, in progress: QuestProgress) -> IslandState {
        guard path.isOpen(world.world, in: progress) else { return .closed }
        if let stars = progress.stars(for: world.champion.rival) {
            return .beaten(stars: stars)
        }
        return .open
    }
}
