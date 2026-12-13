import AVFAudio
import OSLog

@MainActor
final class GardenAudio {
    nonisolated enum Clip: String, CaseIterable {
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
