import Foundation

/// Everything that makes one avatar: who it is and how it dances.
/// Rig proportions, skins and renderer join in AV-1 step 5 and AV-2.
struct AvatarDefinition: Sendable {
    let id: AvatarID
    let motion: MotionSet
}

/// All avatars that ship with the app. Owning one is app state; this only says what exists.
enum AvatarCatalog {
    static let definitions: [AvatarDefinition] = [.bau]

    static func definition(for id: AvatarID) -> AvatarDefinition? {
        definitions.first { $0.id == id }
    }
}
