import os
import SwiftUI

/// The screens that give a TV its own picture (F9). Names the screen in the log.
enum TVScreen: String {
    case studio
    case dancerPicker
    case nowYou
    case tvGuide
    /// The battle against a rival (F18).
    case battle
    /// A world's map (F21).
    case worldMap
    /// The overworld, the first screen (F23).
    case overworld
    /// A world's Show, its practice field (F24).
    case show
}

extension View {
    /// Shows `content` on a TV connected by AirPlay Screen Mirroring (or by a cable) instead of a
    /// mirror of the phone, while this screen is the top one (F9, `docs/airplay-tv.md`).
    ///
    /// The system decides when: this screen is showing and a display is connected. Only a parent
    /// can connect one, in Control Center; the app can't. Nothing on the TV can be touched, so the
    /// phone keeps every control. iOS 27 and later; before that the TV keeps mirroring the phone.
    ///
    /// Logs (subsystem `BeatBau`, category `TVStage`) when the screen registers, when the system
    /// says a TV is available or gone, and when the picture appears on it or leaves it.
    ///
    /// `onAvailabilityChange` hears the TV come and go. A screen shown while the TV is on first
    /// hears `false`, then `true`; the overworld's own registration (F23), under every other
    /// screen, hears only the real changes.
    @ViewBuilder
    func tvStage<Content: View>(
        _ screen: TVScreen,
        onAvailabilityChange: (@MainActor (Bool) -> Void)? = nil,
        @ViewBuilder _ content: @escaping () -> Content
    ) -> some View {
        if #available(iOS 27.0, *) {
            sceneAccessory {
                ExternalNonInteractiveAccessory {
                    content()
                        .onAppear { TVStageLog.pictureShown(on: screen) }
                        .onDisappear { TVStageLog.pictureGone(from: screen) }
                }
                .onAvailabilityChange { isAvailable in
                    TVStageLog.availabilityChanged(isAvailable, for: screen)
                    onAvailabilityChange?(isAvailable)
                }
            }
            .onAppear { TVStageLog.registered(screen) }
        } else {
            self
        }
    }
}

/// What the TV accessory reports. Notice level, so it shows in Xcode's console and the device log.
private enum TVStageLog {
    private static let logger = Logger(subsystem: "BeatBau", category: "TVStage")

    static func registered(_ screen: TVScreen) {
        logger.notice("TV accessory registered: \(screen.rawValue, privacy: .public)")
    }

    static func availabilityChanged(_ isAvailable: Bool, for screen: TVScreen) {
        logger.notice("TV available for \(screen.rawValue, privacy: .public): \(isAvailable, privacy: .public)")
    }

    static func pictureShown(on screen: TVScreen) {
        logger.notice("TV picture shown: \(screen.rawValue, privacy: .public)")
    }

    static func pictureGone(from screen: TVScreen) {
        logger.notice("TV picture gone: \(screen.rawValue, privacy: .public)")
    }
}
