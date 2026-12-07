import AvatarKit
import SwiftUI

/// The stage: the dancing character, the colour picker and the way into "Jetzt du!".
struct StageView: View {
    let store: StudioStore
    let onNowYou: () -> Void

    private static let beatSpring = Animation.spring(response: 0.2, dampingFraction: 0.55)
    private static let swatchSize: CGFloat = Theme.minTouch

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: Theme.panelCorner, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color(red: 0.80, green: 0.90, blue: 1.0), Color(red: 0.96, green: 0.90, blue: 1.0)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )

            let pose = store.stageCue.transitionalPose(for: StudioStore.dancer)
            CharacterFigure(pose: pose, color: store.routine.characterColor)
                .animation(Self.beatSpring, value: pose)
                .padding(.vertical, 8)

            if let playhead = store.playhead, playhead.section == .countIn {
                Text(verbatim: "\(playhead.displayNumber)")
                    .font(.system(size: 120, weight: .black, design: .rounded))
                    .foregroundStyle(Theme.accent.opacity(0.85))
                    .id(playhead.absoluteBeat)
                    .transition(.scale(scale: 1.6).combined(with: .opacity))
                    .accessibilityIdentifier("countInNumber")
            }
        }
        .animation(.spring(response: 0.2, dampingFraction: 0.7), value: store.playhead?.absoluteBeat)
        .overlay(alignment: .topLeading) { colorPicker.padding(8) }
        .overlay(alignment: .topTrailing) { nowYouButton.padding(8) }
    }

    private var colorPicker: some View {
        VStack(spacing: 6) {
            ForEach(CharacterColor.allCases, id: \.self) { color in
                let isSelected = store.routine.characterColor == color
                Button {
                    store.setCharacterColor(color)
                } label: {
                    Circle()
                        .fill(color.body)
                        .padding(isSelected ? 4 : 10)
                        .overlay { Circle().strokeBorder(.white, lineWidth: isSelected ? 5 : 0) }
                        .frame(width: Self.swatchSize, height: Self.swatchSize)
                        .contentShape(Circle())
                }
                .buttonStyle(.plain)
                .animation(.snappy(duration: 0.15), value: isSelected)
                .accessibilityLabel(color.label)
                .accessibilityAddTraits(isSelected ? .isSelected : [])
                .accessibilityIdentifier("color-\(color.rawValue)")
            }
        }
    }

    private var nowYouButton: some View {
        Button(action: onNowYou) {
            VStack(spacing: 0) {
                Image(systemName: "figure.dance")
                    .font(.system(size: 30, weight: .bold))
                Text("nowYou.title")
                    .font(Theme.label(16))
            }
            .foregroundStyle(.white)
            .padding(.horizontal, 12)
            .frame(minWidth: 96, minHeight: 76)
            .background(Color.orange, in: RoundedRectangle(cornerRadius: Theme.cardCorner, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("nowYou")
    }
}
