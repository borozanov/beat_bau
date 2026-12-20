import AvatarKit
import BeatBauCore
import SwiftUI

/// The launch splash (F10): Bau hopping gently above the app's name, on the studio's
/// background. With Reduce Motion on, Bau stands still. `SplashStore` decides how long it shows.
struct SplashView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isUp = false

    /// The app's name is a brand, the same in every language.
    private static let title = "BeatBau"
    private static let titleSize: CGFloat = 56
    private static let dancerHeight: CGFloat = 300
    private static let hopHeight: CGFloat = 14
    private static let swayDegrees = 4.0
    private static let hop = Animation.easeInOut(duration: 0.45).repeatForever(autoreverses: true)
    private static let spacing: CGFloat = 24

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()
            VStack(spacing: Self.spacing) {
                AvatarView(
                    avatar: DancerSelection.starter.avatar,
                    skin: DancerSelection.starter.skin,
                    cue: .idle
                )
                .frame(height: Self.dancerHeight)
                .offset(y: isUp ? -Self.hopHeight : 0)
                .rotationEffect(.degrees(isUp ? Self.swayDegrees : -Self.swayDegrees), anchor: .bottom)
                Text(verbatim: Self.title)
                    .font(Theme.label(Self.titleSize))
                    .foregroundStyle(Theme.accent)
            }
        }
        .onAppear {
            guard !reduceMotion else { return }
            withAnimation(Self.hop) {
                isUp = true
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: Self.title))
        .accessibilityIdentifier("splash")
    }
}

/// Shows the splash over `content` until `SplashStore` hides it, then fades it away. The
/// content is built underneath at once, so the first screen, the overworld (F23), gets ready
/// (audio included) meanwhile, but it is hidden from VoiceOver until the splash is gone.
struct SplashContainer<Content: View>: View {
    let splash: SplashStore
    @ViewBuilder let content: () -> Content

    var body: some View {
        ZStack {
            content()
                .accessibilityHidden(splash.isShowing)
            if splash.isShowing {
                SplashView()
                    .transition(.opacity)
            }
        }
        .animation(SplashFade.animation, value: splash.isShowing)
        .task {
            await splash.run()
        }
    }
}

private enum SplashFade {
    static let animation = Animation.easeOut(duration: 0.35)
}

#Preview {
    SplashView()
}
