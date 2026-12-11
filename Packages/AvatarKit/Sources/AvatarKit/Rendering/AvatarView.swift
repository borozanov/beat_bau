import SwiftUI

/// The dancing avatar. The app says who dances, in which skin, and what is happening
/// musically; everything about how that looks and moves is decided here.
public struct AvatarView: View {
    private let avatar: AvatarID
    private let skin: SkinID
    private let cue: StageCue

    /// The pose the body is moving into. Kept here, not derived per render, so each new pose
    /// can turn on from the previous one the short way (the spin always forward).
    @State private var targetPose = Pose.neutral
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// An unknown avatar dances as the starter avatar; an unknown skin shows the avatar's default skin.
    public init(avatar: AvatarID, skin: SkinID, cue: StageCue) {
        self.avatar = avatar
        self.skin = skin
        self.cue = cue
    }

    public var body: some View {
        let dancer = AvatarCatalog.definition(for: avatar) ?? .bau
        let transition = Performer(catalog: .standard).transition(for: cue, by: dancer)
        CharacterFigure(pose: targetPose, figure: dancer.figure, skin: dancer.skin(skin))
            .onChange(of: transition, initial: true) { _, next in
                withAnimation(Self.animation(for: next)) {
                    var pose = next.pose.shortestTurn(after: targetPose.spin)
                    if reduceMotion {
                        pose.swirl = 0
                    }
                    targetPose = pose
                }
            }
    }

    private static func animation(for transition: PoseTransition) -> Animation {
        let seconds = transition.duration / .seconds(1)
        switch transition.curve {
        case .easeOut: return .easeOut(duration: seconds)
        case .easeInOut: return .easeInOut(duration: seconds)
        case .linear: return .linear(duration: seconds)
        case .easeIn: return .easeIn(duration: seconds)
        }
    }
}

/// The avatar's head and shoulders, standing still: for a button that shows who dances.
/// Clip it to the button's shape; the hair can reach the edges.
public struct AvatarPortrait: View {
    private let avatar: AvatarID
    private let skin: SkinID

    /// An unknown avatar shows the starter avatar; an unknown skin shows the avatar's default skin.
    public init(avatar: AvatarID, skin: SkinID) {
        self.avatar = avatar
        self.skin = skin
    }

    public var body: some View {
        let dancer = AvatarCatalog.definition(for: avatar) ?? .bau
        CharacterFigure(pose: .neutral, figure: dancer.figure, skin: dancer.skin(skin), framing: .portrait)
    }
}

#Preview("Dancers") {
    HStack {
        ForEach(AvatarCatalog.all) { avatar in
            AvatarView(
                avatar: avatar.id,
                skin: .berry,
                cue: .dance(DanceBeat(move: .jump, beat: 0, isOffBeat: false, beatDuration: .milliseconds(600)))
            )
        }
    }
    .padding()
}

#Preview("Portraits") {
    HStack {
        ForEach(AvatarCatalog.all) { avatar in
            AvatarPortrait(avatar: avatar.id, skin: .ocean)
                .frame(width: 72, height: 72)
                .background(.white)
                .clipShape(Circle())
        }
    }
    .padding()
    .background(.gray)
}
