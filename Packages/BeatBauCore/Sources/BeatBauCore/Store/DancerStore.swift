import AvatarKit
import Foundation
import Observation
import os

/// The single source of truth for the child's dancer, shared by every screen.
/// Separate from `StudioStore` so the dancer (later: wardrobe, unlocks) and the routine
/// editor can grow independently. Every shipped avatar is a starter avatar for now, so the
/// child can pick any of them; an ownership check arrives with the first avatar to earn or buy.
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

    /// Every avatar the child can dance as, in picker order (the starter avatar first).
    public var avatars: [AvatarInfo] {
        AvatarCatalog.all
    }

    /// The skins the dancer can wear, in picker order.
    public var skins: [SkinInfo] {
        AvatarCatalog.info(for: dancer.avatar)?.skins ?? []
    }

    /// The dancer as it would be as another avatar: in the same colour if that avatar has it,
    /// otherwise in that avatar's default skin. For a picker's previews and for `setAvatar`.
    public func selection(as avatar: AvatarID) -> DancerSelection {
        DancerSelection(avatar: avatar, skin: dancer.skin).resolved()
    }

    /// Switches the dancer to another avatar and saves it, keeping the colour where it can
    /// (see `selection(as:)`). An avatar this app version doesn't know is ignored.
    public func setAvatar(_ avatar: AvatarID) {
        guard AvatarCatalog.info(for: avatar) != nil else {
            logger.error("Ignoring avatar \(avatar.rawValue), which this version doesn't know")
            return
        }
        guard avatar != dancer.avatar else { return }
        dancer = selection(as: avatar)
        save()
    }

    /// Dresses the dancer in a skin and saves it. A skin the dancer doesn't have is ignored.
    public func setSkin(_ skin: SkinID) {
        guard skins.contains(where: { $0.id == skin }) else {
            logger.error("Ignoring skin \(skin.rawValue), which \(self.dancer.avatar.rawValue) doesn't have")
            return
        }
        guard skin != dancer.skin else { return }
        dancer.skin = skin
        save()
    }

    private func save() {
        do {
            try repository.save(dancer)
        } catch {
            logger.error("Could not save the dancer: \(error)")
        }
    }
}
