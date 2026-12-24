import AvatarKit
import SwiftUI

/// One of the app's dancers, caught in the middle of a move: the app's own drawing, not a copy.
/// `width` sizes it; the frame keeps the proportions the dancer has on the stage.
struct StillDancer: View {
    let avatar: AvatarID
    let skin: SkinID
    /// `nil` stands still.
    let move: MoveID?
    let width: CGFloat
    /// Moves switch sides from beat to beat: 0 raises the arm on the right of the picture, 1 the
    /// one on the left.
    var beat = 0

    /// Height over width of a dancer's frame, with room above for the jump.
    static let aspect: CGFloat = 4 / 3
    /// A picture shows only where the move ends, so the way there takes no time.
    private static let instant = Duration.milliseconds(1)

    var body: some View {
        AvatarView(
            avatar: avatar,
            skin: skin,
            cue: .dance(DanceBeat(move: move, beat: beat, isOffBeat: false, beatDuration: Self.instant))
        )
        .frame(width: width, height: width * Self.aspect)
    }
}
