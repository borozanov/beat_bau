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
    /// How much of a round face its rim may cover, as a share of the face: every rim in the app is a
    /// little narrower. A head that reaches high stays clear of it.
    static let portraitRim = 0.1
    /// How far above the head's centre a portrait of a very high head may be centred. Any further and
    /// the face would sit at the bottom, so from there on the portrait shows more instead.
    static let portraitRise = 0.02

    /// How far the canvas reaches past the space the dancer gets, above it and to both sides, in
    /// figure units: enough for the unicorn's horn at the top of a jump and a hand in a sway (I-043).
    static let bleed = 0.12

    /// `reach` is how far above the head's centre the figure reaches; it only matters for a portrait.
    static func layout(_ framing: Framing, in size: CGSize, head: CGPoint, reach: Double = 0) -> FigureLayout {
        switch framing {
        case .fullBody:
            fullBody(in: size)
        case .portrait:
            portrait(in: size, head: head, reach: reach)
        }
    }

    static func fullBody(in size: CGSize) -> FigureLayout {
        let unit = min(
            size.height / (HumanoidSkeleton.Proportion.totalHeight + groundMargin),
            size.width / figureWidth
        )
        return FigureLayout(unit: unit, origin: CGPoint(x: size.width / 2, y: size.height - groundMargin * unit))
    }

    /// The bleed in canvas points, for a figure in a space of this size.
    static func bleed(in size: CGSize) -> Double {
        bleed * fullBody(in: size).unit
    }

    /// A head that reaches higher than the frame has room for (the unicorn's horn) moves down first,
    /// showing less of its shoulders, then gets a little smaller, until it is clear of the rim.
    static func portrait(in size: CGSize, head: CGPoint, reach: Double = 0) -> FigureLayout {
        let insideRim = 1 - 2 * portraitRim
        let usualHalf = portraitSpan / 2
        let drop = max(min(portraitDrop, usualHalf * insideRim - reach), -portraitRise)
        let half = max(usualHalf, (reach + drop) / insideRim)
        let unit = min(size.width, size.height) / (2 * half)
        let center = CGPoint(x: head.x, y: head.y + drop)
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
