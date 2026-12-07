import BeatBauCore
import QuartzCore

/// Fires once per display refresh, so the playhead is re-read from the audio clock every frame.
@MainActor
final class DisplayLinkTicker: NSObject, FrameTicker {
    private var link: CADisplayLink?
    private var onFrame: (@MainActor () -> Void)?

    func start(onFrame: @escaping @MainActor () -> Void) {
        stop()
        self.onFrame = onFrame
        let link = CADisplayLink(target: self, selector: #selector(step))
        link.add(to: .main, forMode: .common)
        self.link = link
    }

    func stop() {
        link?.invalidate()
        link = nil
        onFrame = nil
    }

    @objc private func step() {
        onFrame?()
    }
}
