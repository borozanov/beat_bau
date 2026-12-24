import AvatarKit
import Foundation
import WorldKit

/// Where a step on a world's path stands for the child (F21).
public enum StepState: Equatable, Sendable {
    /// Passed, with its best stars.
    case passed(stars: Int)
    /// Ready to play: the next step, or one to play again.
    case open
    /// Not yet: an earlier step comes first.
    case closed
}

/// The worlds in the order a child walks them, and the rules of the walk (D16, F21): pure, read
/// from the quest progress.
/// - The first world is always open; each next world opens when the previous world's champion is
///   beaten.
/// - In an open world the stops open one after another, and the finale after the last stop. Once
///   the champion is beaten, every step stays open, to play again for stars.
/// - A world's Show (F24) stands beside its path: open as soon as the world is, and passed once a
///   dance there played to its end. Nothing on the path waits for it.
/// - A world is whole from the start (D20): an open world shows its whole backdrop and plays its
///   whole band at every step; only a world not open yet is grey and still, its calm lock (D16).
public struct WorldPath: Equatable, Sendable {
    public let worlds: [WorldScript]

    public init(worlds: [WorldScript]) {
        self.worlds = worlds
    }

    /// The worlds of the alpha: the jungle, Ice (D16), Candy (D21), then Clouds (D23).
    public static let alpha = WorldPath(worlds: [.jungle, .ice, .candy, .clouds])

    /// Every world's champion, in path order.
    public var champions: [RivalScript] {
        worlds.map(\.champion)
    }

    public func world(_ id: WorldID) -> WorldScript? {
        worlds.first { $0.world == id }
    }

    /// The world after this one on the path; `nil` for the last world or one the path lacks.
    public func world(after id: WorldID) -> WorldScript? {
        guard let index = worlds.firstIndex(where: { $0.world == id }), index + 1 < worlds.count else { return nil }
        return worlds[index + 1]
    }

    /// The world before this one on the path; `nil` for the first world or one the path lacks.
    public func world(before id: WorldID) -> WorldScript? {
        guard let index = worlds.firstIndex(where: { $0.world == id }), index > 0 else { return nil }
        return worlds[index - 1]
    }

    /// The world the child is in now: the first whose champion isn't beaten yet, or the last once
    /// every champion is. `nil` only for a path without worlds.
    public func currentWorld(in progress: QuestProgress) -> WorldScript? {
        worlds.first { !progress.hasBeaten($0.champion.rival) } ?? worlds.last
    }

    /// The world to open for a dancer the child hasn't won: the world whose champion gives it, once
    /// that world is open; before that, the world the child is in now, on the way to it. `nil` if
    /// no champion on the path gives the dancer.
    public func world(toWin avatar: AvatarID, in progress: QuestProgress) -> WorldScript? {
        guard let world = worlds.first(where: { $0.champion.reward == avatar }) else { return nil }
        return isOpen(world.world, in: progress) ? world : currentWorld(in: progress)
    }

    /// Whether a child can enter a world; a world this path doesn't have is never open.
    public func isOpen(_ world: WorldID, in progress: QuestProgress) -> Bool {
        guard let index = worlds.firstIndex(where: { $0.world == world }) else { return false }
        return index == 0 || progress.hasBeaten(worlds[index - 1].champion.rival)
    }

    /// Where a step of a world stands. In a closed world every step is closed.
    public func state(of step: WorldStep, in world: WorldScript, progress: QuestProgress) -> StepState {
        guard isOpen(world.world, in: progress) else { return .closed }
        switch step {
        case .finale:
            if let stars = progress.stars(for: world.champion.rival) {
                return .passed(stars: stars)
            }
            return allStopsPassed(in: world, progress: progress) ? .open : .closed
        case let .stop(id):
            if let stars = progress.stars(forStop: id, in: world.world) {
                return .passed(stars: stars)
            }
            return isReached(id, in: world, progress: progress) ? .open : .closed
        }
    }

    /// Where a world's Show stands (F24): open from the start in an open world, passed once a dance
    /// there played to its end (with the stars it was recorded with), closed in a closed world.
    /// `nil` for a world without a Show.
    public func showState(in world: WorldScript, progress: QuestProgress) -> StepState? {
        guard world.show != nil else { return nil }
        guard isOpen(world.world, in: progress) else { return .closed }
        if let stars = progress.stars(forStop: .show, in: world.world) {
            return .passed(stars: stars)
        }
        return .open
    }

    /// The visit to a world's Show, while it is open or passed; `nil` in a closed world or one
    /// without a Show.
    public func showVisit(in world: WorldScript, progress: QuestProgress) -> ShowVisit? {
        guard let show = world.show, showState(in: world, progress: progress) != .closed else { return nil }
        return ShowVisit(world: world.world, show: show)
    }

    /// The step a child should play next: the first open step that isn't passed yet, or `nil` once
    /// every step is passed (or the world is closed).
    public func nextStep(in world: WorldScript, progress: QuestProgress) -> WorldStep? {
        world.steps.first { state(of: $0, in: world, progress: progress) == .open }
    }

    /// How a world looks on the maps (D20): whole, every layer, once it is open; asleep, grey and
    /// still, while it isn't open yet.
    public func layers(of world: WorldScript, progress: QuestProgress) -> WorldLayers {
        isOpen(world.world, in: progress) ? .all : .asleep
    }

    /// The battle for a step, if the step is open or passed (a passed one plays again).
    public func battle(for step: WorldStep, in world: WorldScript, progress: QuestProgress) -> WorldBattle? {
        guard state(of: step, in: world, progress: progress) != .closed else { return nil }
        return world.battle(for: step)
    }

    private func allStopsPassed(in world: WorldScript, progress: QuestProgress) -> Bool {
        world.stops.allSatisfy { progress.stars(forStop: $0.id, in: world.world) != nil }
    }

    /// A stop is reached when every stop before it is passed, or once the champion is beaten.
    private func isReached(_ id: StopID, in world: WorldScript, progress: QuestProgress) -> Bool {
        if progress.hasBeaten(world.champion.rival) { return true }
        let before = world.stops.prefix { $0.id != id }
        return before.allSatisfy { progress.stars(forStop: $0.id, in: world.world) != nil }
    }
}
