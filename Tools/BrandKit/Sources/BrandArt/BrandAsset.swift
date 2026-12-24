import CoreGraphics
import SwiftUI

/// Every picture BeatBau needs outside the app, and the app icon. The sizes and safe areas are the
/// stores' own (checked 2026-12-24): App Store Connect "Creative assets specifications", Play
/// Console Help "Add preview assets". Facebook publishes no safe area; phones cut the cover to 16:9.
public enum BrandAsset: String, CaseIterable, Sendable {
    case appIconLight = "app-icon/AppIcon-light"
    case appIconDark = "app-icon/AppIcon-dark"
    case appIconTinted = "app-icon/AppIcon-tinted"
    case appStoreHeader = "app-store/product-page-header"
    case appStoreSearch = "app-store/search-results"
    case appStoreUniversal = "app-store/universal"
    case playIcon = "google-play/icon"
    case playFeature = "google-play/feature-graphic"
    case facebookCover = "facebook/cover"
    case facebookProfile = "facebook/profile-picture"
    case facebookLink = "facebook/link-preview"
    case wordmark = "logo/wordmark"

    static let appIcons: [BrandAsset] = [.appIconLight, .appIconDark, .appIconTinted]
    private static let wordmarkHeight = 400

    func spec() throws -> AssetSpec {
        switch self {
        case .appIconLight, .appIconDark, .appIconTinted, .facebookProfile: try opaque(1024, 1024)
        case .appStoreHeader: try opaque(3840, 1646)
        case .appStoreSearch: try opaque(3840, 2560)
        case .appStoreUniversal: try opaque(5244, 2950)
        // Google Play asks for a 32-bit PNG, alpha channel included, though nothing is see-through.
        case .playIcon: try AssetSpec(name: rawValue, pixelWidth: 512, pixelHeight: 512, isOpaque: false)
        case .playFeature: try opaque(1024, 500)
        // Twice the 851 × 315 Facebook shows, for sharp screens.
        case .facebookCover: try opaque(1702, 630)
        case .facebookLink: try opaque(1200, 630)
        case .wordmark:
            try AssetSpec(
                name: rawValue,
                pixelWidth: Int((CGFloat(Self.wordmarkHeight) * WordmarkShape.aspect).rounded(.up)),
                pixelHeight: Self.wordmarkHeight,
                isOpaque: false
            )
        }
    }

    /// Where a banner's name and faces have to be; `nil` for pictures that aren't banners.
    var safeArea: CGRect? {
        switch self {
        case .appStoreHeader: CGRect(x: 1097, y: 493, width: 1646, height: 661)
        case .appStoreSearch: CGRect(x: 836, y: 765, width: 2168, height: 1030)
        case .appStoreUniversal: CGRect(x: 1921, y: 660, width: 1402, height: 962)
        // Google only says "near the centre": 15 % off each side, 10 % off top and bottom.
        case .playFeature: CGRect(x: 154, y: 50, width: 716, height: 400)
        // The middle 16:9 a phone shows (1120 px wide), with a margin.
        case .facebookCover: CGRect(x: 321, y: 32, width: 1060, height: 566)
        case .facebookLink: CGRect(x: 60, y: 40, width: 1080, height: 550)
        default: nil
        }
    }

    /// How small the wagon gets so that a circle doesn't cut it.
    private static let circleScale: CGFloat = 0.82

    @MainActor @ViewBuilder
    func artwork(size: CGSize) -> some View {
        switch self {
        case .appIconLight, .playIcon: IconArt(look: .light, side: size.width)
        case .appIconDark: IconArt(look: .dark, side: size.width)
        case .appIconTinted: IconArt(look: .tinted, side: size.width)
        case .facebookProfile: IconArt(look: .light, side: size.width, rideScale: Self.circleScale)
        case .wordmark: Wordmark(height: size.height, color: Theme.accent)
        case .appStoreHeader, .appStoreSearch, .appStoreUniversal, .playFeature, .facebookCover, .facebookLink:
            if let safeArea {
                BannerArt(size: size, safeArea: safeArea)
            }
        }
    }

    private func opaque(_ width: Int, _ height: Int) throws -> AssetSpec {
        try AssetSpec(name: rawValue, pixelWidth: width, pixelHeight: height, isOpaque: true)
    }
}
