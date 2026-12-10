import BeatBauCore
import SwiftUI

/// How a parent puts the studio on the TV (F9), in three pictures and no words: swipe down from
/// the top-right corner, tap Screen Mirroring, pick the TV. Only Control Center can start
/// mirroring; the app can't. With the TV on, the same steps end in stopping it.
///
/// The steps light up one after another, so their order reads without text; with Reduce Motion
/// they stand still. Not tied to the music, so a plain animation times it.
struct TVGuideView: View {
    let store: StudioStore

    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private static let stepSize: CGFloat = 96
    private static let symbolSize: CGFloat = 44
    private static let arrowSize: CGFloat = 18
    private static let litScale = 1.12
    private static let litBorder: CGFloat = 4
    private static let stepFade = 0.35
    private static let stepHold = 0.9
    private static let stepPhases = [0, 1, 2]
    /// Just the close button and the steps; a taller sheet would hide more of the stage.
    private static let sheetHeight: CGFloat = 260

    var body: some View {
        VStack(spacing: Theme.spacing * 2) {
            HStack {
                Spacer()
                closeButton
            }
            Spacer(minLength: 0)
            steps
            Spacer(minLength: 0)
        }
        .padding(Theme.spacing * 2)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.background.ignoresSafeArea())
        .presentationDetents([.height(Self.sheetHeight)])
    }

    @ViewBuilder
    private var steps: some View {
        if reduceMotion {
            stepRow(lit: nil)
        } else {
            PhaseAnimator(Self.stepPhases) { phase in
                stepRow(lit: phase)
            } animation: { _ in
                .easeInOut(duration: Self.stepFade).delay(Self.stepHold)
            }
        }
    }

    private func stepRow(lit: Int?) -> some View {
        let isConnected = store.isTVConnected
        return HStack(spacing: Theme.spacing) {
            step(openControlCenter, label: "tv.guide.openControlCenter", isLit: lit == 0)
            arrow
            step(symbol("rectangle.on.rectangle"), label: "tv.guide.screenMirroring", isLit: lit == 1)
            arrow
            step(
                symbol(isConnected ? "tv.slash" : "tv"),
                label: isConnected ? "tv.guide.stop" : "tv.guide.chooseTV",
                isLit: lit == 2
            )
        }
    }

    /// The iPhone with an arrow down from its top-right corner, where Control Center opens.
    private var openControlCenter: some View {
        symbol("iphone")
            .overlay(alignment: .topTrailing) {
                Image(systemName: "arrow.down")
                    .font(.system(size: Self.arrowSize, weight: .black))
                    .foregroundStyle(Theme.accent)
                    .offset(x: Self.arrowSize / 2, y: -Self.arrowSize / 2)
            }
    }

    private func symbol(_ name: String) -> some View {
        Image(systemName: name)
            .font(.system(size: Self.symbolSize, weight: .semibold))
            .foregroundStyle(Theme.ink)
    }

    private func step(_ picture: some View, label: LocalizedStringKey, isLit: Bool) -> some View {
        picture
            .frame(width: Self.stepSize, height: Self.stepSize)
            .background(Theme.panel, in: RoundedRectangle(cornerRadius: Theme.cardCorner, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.cardCorner, style: .continuous)
                    .strokeBorder(isLit ? Theme.highlight : .clear, lineWidth: Self.litBorder)
            }
            .scaleEffect(isLit ? Self.litScale : 1)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(label)
    }

    private var arrow: some View {
        Image(systemName: "chevron.right")
            .font(.system(size: Self.arrowSize, weight: .black))
            .foregroundStyle(Theme.ink.opacity(0.4))
            .accessibilityHidden(true)
    }

    private var closeButton: some View {
        Button { dismiss() } label: {
            Image(systemName: "xmark")
                .font(.system(size: 26, weight: .heavy))
                .foregroundStyle(Theme.ink)
                .frame(width: Theme.minTouch, height: Theme.minTouch)
                .background(Theme.emptySlot, in: Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("control.close")
        .accessibilityIdentifier("tvGuideClose")
    }
}
