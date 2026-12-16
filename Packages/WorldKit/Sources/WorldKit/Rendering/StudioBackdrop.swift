import SwiftUI

/// The studio, the place every child starts in: sky blue at the top to lilac at the bottom, as the
/// stage has always looked, on the phone and on the TV. It stands still.
struct StudioBackdrop: View {
    static let top = Color(red: 0.80, green: 0.90, blue: 1.0)
    static let bottom = Color(red: 0.96, green: 0.90, blue: 1.0)

    var body: some View {
        LinearGradient(colors: [Self.top, Self.bottom], startPoint: .top, endPoint: .bottom)
    }
}
