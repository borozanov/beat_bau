/// A note at a place in the bar: a count, and whether it falls on the off-beat.
struct Hit {
    let count: Int
    let isOffBeat: Bool
    let frequency: Double
}

/// A bar has eight counts, as the beat train does.
enum Bar {
    static let counts = 8
}

extension Mix {
    /// Adds a pattern of notes, once per bar of eight counts: how every world plays its tune.
    mutating func add(
        _ hits: [Hit],
        framesPerBeat: Int,
        counts: Int,
        gain: Float,
        voice: (Double) -> [Float]
    ) {
        for barStart in stride(from: 0, to: counts, by: Bar.counts) {
            for hit in hits where barStart + hit.count < counts {
                let offset = (barStart + hit.count) * framesPerBeat + (hit.isOffBeat ? framesPerBeat / 2 : 0)
                add(voice(hit.frequency), at: offset, gain: gain)
            }
        }
    }
}
