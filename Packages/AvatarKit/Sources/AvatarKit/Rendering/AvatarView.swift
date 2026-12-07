import SwiftUI

/// The dancing avatar. The app says who dances, in which skin, and what is happening
/// musically; everything about how that looks and moves is decided here.
public struct AvatarView: View {
    private let avatar: AvatarID
    private let skin: SkinID
    private let cue: StageCue

    /// The spring that carries the body from pose to pose on each beat.
    private static let beatSpring = Animation.spring(response: 0.2, dampingFraction: 0.55)

    /// An unknown avatar dances as the starter avatar; an unknown skin shows the avatar's default skin.
    public init(avatar: AvatarID, skin: SkinID, cue: StageCue) {
        self.avatar = avatar
        self.skin = skin
        self.cue = cue
    }

    public var body: some View {
        let dancer = AvatarCatalog.definition(for: avatar) ?? .bau
        let pose = Performer(catalog: .standard).pose(for: cue, by: dancer)
        CharacterFigure(pose: pose, skin: dancer.skin(skin))
            .animation(Self.beatSpring, value: pose)
    }
}

#Preview {
    AvatarView(
        avatar: .bau,
        skin: .berry,
        cue: .dance(DanceBeat(move: .jump, beat: 0, isOffBeat: false, isMirrored: false, beatDuration: .milliseconds(600)))
    )
    .padding()
}
