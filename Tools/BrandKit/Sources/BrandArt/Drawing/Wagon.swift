import SwiftUI

/// A wagon of the beat train as a toy: an open box with a rim, on two wheels, with beat dots on
/// its side like the ones on a long card (F20). Its frame holds the box and the wheels.
struct Wagon: View {
    let width: CGFloat
    let paint: Color
    let rim: Color
    /// How many beat dots are on the side, and how many of them are filled.
    var dots = 4
    var filledDots = 1
    /// Height over width of the whole wagon, wheels included; a wagon for more riders is flatter.
    var aspect = Self.standardAspect

    nonisolated static let standardAspect: CGFloat = 0.56
    /// How much of the wagon's height is box; the rest is wheels.
    private static let boxShare: CGFloat = 0.78

    /// How far below the wagon's top riders are cut off: behind the rim, so nothing of them, a tail
    /// for example, shows beside or under the box.
    static func rimMiddle(ofWidth width: CGFloat) -> CGFloat {
        width * Part.rimHeight / 2
    }

    private enum Part {
        static let corner: CGFloat = 0.11
        static let rimHeight: CGFloat = 0.13
        static let rimOverhang: CGFloat = 0.03
        static let wheel: CGFloat = 0.25
        static let hub: CGFloat = 0.09
        static let wheelInset: CGFloat = 0.13
        static let dot: CGFloat = 0.09
        static let dotSpacing: CGFloat = 0.065
        static let dotLine: CGFloat = 0.018
    }

    var body: some View {
        let height = width * aspect
        ZStack(alignment: .top) {
            HStack {
                wheel
                Spacer(minLength: 0)
                wheel
            }
            .padding(.horizontal, width * Part.wheelInset)
            .frame(height: height, alignment: .bottom)
            box.frame(height: height * Self.boxShare)
        }
        .frame(width: width, height: height)
    }

    private var box: some View {
        ZStack(alignment: .top) {
            UnevenRoundedRectangle(
                bottomLeadingRadius: width * Part.corner,
                bottomTrailingRadius: width * Part.corner,
                style: .continuous
            )
            .fill(paint)
            .padding(.top, width * Part.rimHeight / 2)
            Capsule()
                .fill(rim)
                .frame(height: width * Part.rimHeight)
                .padding(.horizontal, -width * Part.rimOverhang)
            HStack(spacing: width * Part.dotSpacing) {
                ForEach(0..<dots, id: \.self) { index in
                    Circle()
                        .fill(index < filledDots ? Theme.ink : .white)
                        .overlay { Circle().strokeBorder(Theme.ink, lineWidth: width * Part.dotLine) }
                        .frame(width: width * Part.dot, height: width * Part.dot)
                }
            }
            .frame(maxHeight: .infinity)
            .padding(.top, width * Part.rimHeight)
        }
    }

    private var wheel: some View {
        Circle()
            .fill(Theme.wheel)
            .overlay { Circle().fill(rim).frame(width: width * Part.hub, height: width * Part.hub) }
            .frame(width: width * Part.wheel, height: width * Part.wheel)
    }
}
