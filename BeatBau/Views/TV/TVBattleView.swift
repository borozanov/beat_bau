import AvatarKit
import BeatBauCore
import SwiftUI

/// What the TV shows during a battle (F18): the rival and the child's dancer as big as fits, the
/// rounds as dots above them, the count-in, and the drum's sparkle on every hit. The cards and the
/// drum stay on the phone: nothing here can be touched. It reads the same store and playhead as
/// the phone, so both show the same beat.
struct TVBattleView: View {
    let store: BattleStore
    let dancerStore: DancerStore

    private static let dotSize: CGFloat = 36
    private static let countInSize: CGFloat = 360
    private static let sparkleSize: CGFloat = 220

    var body: some View {
        GeometryReader { proxy in
            let margin = TVLayout.margin(for: proxy.size)
            VStack(spacing: margin / 2) {
                RoundDots(
                    roundIndex: store.battle.roundIndex,
                    roundCount: store.battle.script.rounds.count,
                    isWon: store.battle.earnedStars != nil,
                    dotSize: Self.dotSize
                )
                BattleStageView(store: store, dancer: dancerStore.dancer, countInSize: Self.countInSize)
                    .overlay {
                        SparkleBurst(trigger: store.drumSparkles, reduceMotion: false, size: Self.sparkleSize)
                    }
            }
            .padding(margin)
        }
        .background(Theme.background)
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }
}
