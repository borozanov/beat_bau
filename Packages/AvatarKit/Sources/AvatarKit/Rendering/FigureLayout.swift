import CoreGraphics

/// How much of the dancer a canvas shows.
enum Framing: Sendable {
    /// The whole body standing on the ground, with room above for the highest jump.
    case fullBody
    /// Head and shoulders, for a button that shows who dances.
    case portrait
}

/// Where a figure sits in its canvas. Pure, so the framing rules are unit-tested.
struct FigureLayout: Equatable {
    /// Canvas points per figure unit.
    let unit: Double
    /// Where the figure's origin (the ground under the body) lands on the canvas.
    let origin: CGPoint

    /// Space kept under the feet, in figure units.
    static let groundMargin = 0.04
    /// The widest the figure gets (arms out), in figure units.
    static let figureWidth = 0.95
    /// How many figure units a portrait shows across its shorter side: the head, the hair
    /// (pigtails included) and the shoulders.
    static let portraitSpan = 0.46
    /// How far below the head's centre a portrait is centred, so the shoulders show.
    static let portraitDrop = 0.06

    static func layout(_ framing: Framing, in size: CGSize, head: CGPoint) -> FigureLayout {
        switch framing {
        case .fullBody:
            fullBody(in: size)
        case .portrait:
            portrait(in: size, head: head)
        }
    }

    static func fullBody(in size: CGSize) -> FigureLayout {
        let unit = min(
            size.height / (HumanoidSkeleton.Proportion.totalHeight + groundMargin),
            size.width / figureWidth
        )
        return FigureLayout(unit: unit, origin: CGPoint(x: size.width / 2, y: size.height - groundMargin * unit))
    }

    static func portrait(in size: CGSize, head: CGPoint) -> FigureLayout {
        let unit = min(size.width, size.height) / portraitSpan
        let center = CGPoint(x: head.x, y: head.y + portraitDrop)
        return FigureLayout(
            unit: unit,
            origin: CGPoint(x: size.width / 2 - center.x * unit, y: size.height / 2 - center.y * unit)
        )
    }

    /// Where a point given in figure units lands on the canvas (before sway and spin).
    func place(_ point: CGPoint) -> CGPoint {
        CGPoint(x: origin.x + point.x * unit, y: origin.y + point.y * unit)
    }
}
