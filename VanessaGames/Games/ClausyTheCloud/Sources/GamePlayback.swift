import AVFAudio
import OSLog
import QuartzCore

/// One clock for movement, growth, and drawing. Reset the timestamp whenever the
/// scene becomes inactive so time spent in the background never waters the garden.
final class DisplayClock {
    private var link: CADisplayLink?
    private var previous: CFTimeInterval?
    private var update: ((TimeInterval) -> Void)?

    func start(_ update: @escaping (TimeInterval) -> Void) {
        guard link == nil else { return }
        self.update = update
        let link = CADisplayLink(target: self, selector: #selector(tick))
        link.preferredFrameRateRange = CAFrameRateRange(minimum: 30, maximum: 120, preferred: 60)
        link.add(to: .main, forMode: .common)
        self.link = link
    }

    func tracking(_ touching: Bool) {
        link?.preferredFrameRateRange = CAFrameRateRange(minimum: 30, maximum: 120, preferred: touching ? 120 : 60)
    }

    @objc private func tick(_ sender: CADisplayLink) {
        let now = sender.targetTimestamp
        if let previous { update?(now - previous) }
        previous = now
    }

    func stop() {
        link?.invalidate()
        link = nil
        previous = nil
        update = nil
    }
}

final class GardenAudio {
    enum Clip: String, CaseIterable {
        case meadow, water, bloom, cheer
    }

    private var players: [Clip: AVAudioPlayer] = [:]
    private var started = false

    // Decode away from the display link. Ambient respects Silent Mode and other apps' music.
    @concurrent private static func prepare() async -> sending [Clip: AVAudioPlayer] {
        let logger = Logger(subsystem: "com.adamalix.vanessagames.clausythecloud", category: "Audio")
        var result: [Clip: AVAudioPlayer] = [:]
        do {
            try AVAudioSession.sharedInstance().setCategory(.ambient)
        } catch {
            logger.error("Failed to set ambient audio: \(error)")
            return result
        }
        for clip in Clip.allCases {
            guard let url = Bundle.main.url(forResource: clip.rawValue, withExtension: "mp3") else {
                logger.error("Missing audio clip \(clip.rawValue)")
                continue
            }
            do {
                let player = try AVAudioPlayer(contentsOf: url)
                player.numberOfLoops = clip == .meadow ? -1 : 0
                player.prepareToPlay()
                result[clip] = player
            } catch {
                logger.error("Failed to prepare \(clip.rawValue): \(error)")
            }
        }
        return result
    }

    func load() async {
        if players.isEmpty { players = await Self.prepare() }
    }

    func start(music: Bool, sound: Bool) {
        started = true
        resume(music: music)
        if !sound {
            for (clip, player) in players where clip != .meadow { player.stop() }
        }
    }

    func resume(music: Bool) {
        guard started, let player = players[.meadow] else { return }
        if music {
            if !player.isPlaying { player.play() }
        } else {
            player.pause()
        }
    }

    func play(_ clip: Clip) {
        guard let player = players[clip] else { return }
        player.currentTime = 0
        player.play()
    }

    func pause() {
        for player in players.values { player.pause() }
    }
}
