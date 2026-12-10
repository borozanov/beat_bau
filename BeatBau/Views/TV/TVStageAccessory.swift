import SwiftUI

extension View {
    /// Shows `content` on a TV connected by AirPlay Screen Mirroring (or by a cable) instead of a
    /// mirror of the phone, while this screen is the top one (F9, `docs/airplay-tv.md`).
    ///
    /// The system decides when: this screen is showing and a display is connected. Only a parent
    /// can connect one, in Control Center; the app can't. Nothing on the TV can be touched, so the
    /// phone keeps every control. iOS 27 and later; before that the TV keeps mirroring the phone.
    @ViewBuilder
    func tvStage<Content: View>(@ViewBuilder _ content: @escaping () -> Content) -> some View {
        if #available(iOS 27.0, *) {
            sceneAccessory {
                ExternalNonInteractiveAccessory(content: content)
            }
        } else {
            self
        }
    }
}
