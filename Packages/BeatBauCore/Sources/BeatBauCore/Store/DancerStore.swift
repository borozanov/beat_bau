import AvatarKit
import Foundation
import Observation
import os

/// The single source of truth for the child's dancer, shared by every screen.
/// Separate from `StudioStore` so the dancer (later: wardrobe, unlocks) and the routine
/// editor can grow independently.
@MainActor
@Observable
public final class DancerStore {
    public private(set) var dancer: DancerSelection

    @ObservationIgnored private let repository: any DancerRepository
    @ObservationIgnored private let logger = Logger(subsystem: "BeatBau", category: "DancerStore")

    public init(repository: any DancerRepository) {
        self.repository = repository
        do {
            self.dancer = (try repository.load() ?? .starter).resolved()
        } catch {
            logger.error("Could not restore the dancer, using the starter dancer: \(error)")
            self.dancer = .starter
        }
    }

    /// The skins the dancer can wear, in picker order.
    public var skins: [SkinInfo] {
        AvatarCatalog.info(for: dancer.avatar)?.skins ?? []
    }

    /// Dresses the dancer in a skin and saves it. A skin the dancer doesn't have is ignored.
    public func setSkin(_ skin: SkinID) {
        guard skins.contains(where: { $0.id == skin }) else {
            logger.error("Ignoring skin \(skin.rawValue), which \(self.dancer.avatar.rawValue) doesn't have")
            return
        }
        guard skin != dancer.skin else { return }
        dancer.skin = skin
        do {
            try repository.save(dancer)
        } catch {
            logger.error("Could not save the dancer: \(error)")
        }
    }
}
