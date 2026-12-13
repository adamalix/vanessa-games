import QuartzCore

/// One clock for movement, growth, and drawing. Reset the timestamp whenever the
/// scene becomes inactive so time spent in the background never waters the garden.
@MainActor
public final class DisplayClock {
    private var link: CADisplayLink?
    private var previous: CFTimeInterval?
    private var update: ((TimeInterval) -> Void)?

    public init() {}

    public func start(_ update: @escaping (TimeInterval) -> Void) {
        guard link == nil else { return }
        self.update = update
        let link = CADisplayLink(target: self, selector: #selector(tick))
        link.preferredFrameRateRange = CAFrameRateRange(minimum: 30, maximum: 120, preferred: 60)
        link.add(to: .main, forMode: .common)
        self.link = link
    }

    public func tracking(_ touching: Bool) {
        link?.preferredFrameRateRange = CAFrameRateRange(minimum: 30, maximum: 120, preferred: touching ? 120 : 60)
    }

    @objc private func tick(_ sender: CADisplayLink) {
        let now = sender.targetTimestamp
        if let previous { update?(now - previous) }
        previous = now
    }

    public func stop() {
        link?.invalidate()
        link = nil
        previous = nil
        update = nil
    }
}
