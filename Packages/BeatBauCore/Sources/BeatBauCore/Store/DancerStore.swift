import AvatarKit
import Foundation
import Observation
import os
import WorldKit

/// The single source of truth for the child's dancer, shared by every screen.
/// Separate from `StudioStore` so the dancer (later: wardrobe, unlocks) and the routine
/// editor can grow independently. The child can dance as the avatars they own
/// (`AvatarOwnership`): the starters, and the champions they have beaten (F18, F21); and in the
/// places that are open (`PlaceAccess`): the studio and the worlds they have reached.
@MainActor
@Observable
public final class DancerStore {
    public private(set) var dancer: DancerSelection

    @ObservationIgnored private let repository: any DancerRepository
    @ObservationIgnored private let ownership: any AvatarOwnership
    @ObservationIgnored private let placeAccess: any PlaceAccess
    @ObservationIgnored private let logger = Logger(subsystem: "BeatBau", category: "DancerStore")

    /// A saved dancer the child doesn't own (picked before it was locked, or a win that was lost)
    /// becomes the starter dancer, and a saved place that isn't open shows the studio; the file
    /// changes with the next pick.
    public init(repository: any DancerRepository, ownership: any AvatarOwnership, places: any PlaceAccess) {
        self.repository = repository
        self.ownership = ownership
        self.placeAccess = places
        let saved: DancerSelection
        do {
            saved = (try repository.load() ?? .starter).resolved()
        } catch {
            logger.error("Could not restore the dancer, using the starter dancer: \(error)")
            saved = .starter
        }
        if ownership.owns(saved.avatar) {
            self.dancer = saved
        } else {
            logger.notice("The saved dancer \(saved.avatar.rawValue) isn't owned; using the starter dancer.")
            self.dancer = .starter
        }
        if !places.isOpen(dancer.place) {
            logger.notice("The saved place \(self.dancer.place.rawValue) isn't open; showing the studio.")
            dancer.place = .studio
        }
    }

    /// Every avatar in picker order (the starter avatar first), locked ones included: the
    /// picker shows those calmly (`isOwned`).
    public var avatars: [AvatarInfo] {
        AvatarCatalog.all
    }

    /// Whether the child can dance as an avatar now. Follows the quest progress, so an avatar
    /// won in a battle unlocks at once.
    public func isOwned(_ avatar: AvatarID) -> Bool {
        ownership.owns(avatar)
    }

    /// The skins the dancer can wear, in picker order.
    public var skins: [SkinInfo] {
        AvatarCatalog.info(for: dancer.avatar)?.skins ?? []
    }

    /// The dancer as it would be as another avatar: in the same colour if that avatar has it,
    /// otherwise in that avatar's default skin, in the same place. For a picker's previews and
    /// for `setAvatar`.
    public func selection(as avatar: AvatarID) -> DancerSelection {
        DancerSelection(avatar: avatar, skin: dancer.skin, place: dancer.place).resolved()
    }

    /// The places the studio can dance in (F22): the studio and the place of every world the
    /// child has reached (F21), in path order. Follows the quest progress, so beating a champion
    /// opens the next world's place at once.
    public var places: [WorldInfo] {
        WorldCatalog.all.filter { placeAccess.isOpen($0.id) }
    }

    /// Moves the studio to another place and saves it. A place that isn't open, or that this
    /// version doesn't know, is ignored.
    public func setPlace(_ place: WorldID) {
        guard places.contains(where: { $0.id == place }) else {
            logger.error("Ignoring place \(place.rawValue), which isn't open or this version doesn't know")
            return
        }
        guard place != dancer.place else { return }
        dancer.place = place
        save()
    }

    /// Switches the dancer to another avatar and saves it, keeping the colour where it can
    /// (see `selection(as:)`). An avatar this app version doesn't know, or one the child doesn't
    /// own yet, is ignored.
    public func setAvatar(_ avatar: AvatarID) {
        guard AvatarCatalog.info(for: avatar) != nil else {
            logger.error("Ignoring avatar \(avatar.rawValue), which this version doesn't know")
            return
        }
        guard ownership.owns(avatar) else {
            logger.notice("Ignoring avatar \(avatar.rawValue), which the child hasn't won yet")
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
