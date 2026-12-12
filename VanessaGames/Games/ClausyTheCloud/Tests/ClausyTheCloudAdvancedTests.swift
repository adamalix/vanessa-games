import AVFAudio
@testable import ClausyTheCloud
import SharedGameEngine
import Testing
import UIKit

@MainActor
struct ClausyTheCloudAdvancedTests {
    @Test(arguments: [30, 60, 90, 120])
    func refreshRateDoesNotAffectFlightOrGrowth(frequency: Int) {
        var game = ClausyGameEngine()
        game.aim(at: 0)
        game.run(seconds: 0.1, frequency: frequency)
        #expect(abs(game.cloud - 2.5 * exp(-1.5)) < 1e-9)
        game.run(seconds: 1.4, frequency: frequency)
        #expect(abs(game.plants[0].growth - 1.04 / 2.1) < 1e-9)
        game.run(seconds: 1, frequency: frequency)
        #expect(game.blooms == 0)
        game.run(seconds: 0.1, frequency: frequency)
        #expect(game.blooms == 1)
    }

    @Test func longStallsCannotCompleteFlowers() {
        var game = ClausyGameEngine()
        game.aim(at: 1)
        game.advance(by: 12)
        game.advance(by: -1)
        #expect(game.time == 0.05)
        #expect(game.plants[1].growth == 0)
        #expect(game.cloud > 1)
    }

    @Test func rapidMovementStaysInBoundsAndDoesNotWaterCrossedPots() {
        var game = ClausyGameEngine()
        for index in 0..<1_000 {
            game.aim(at: index.isMultiple(of: 2) ? -10 : 100, dragging: true)
            game.advance(by: 1 / 120)
            #expect((0...5).contains(game.cloud))
        }
        #expect(game.selected == 5)
        #expect(game.plants.allSatisfy { $0.growth == 0 })
        game.aim(at: .infinity)
        #expect(game.selected == 5)
    }

    @Test(arguments: [
        CGSize(width: 320, height: 568), CGSize(width: 844, height: 390),
        CGSize(width: 1024, height: 1366), CGSize(width: 1920, height: 1080)
    ])
    func everyPotHasAReachableTarget(size: CGSize) {
        let board = GardenLayout(size)
        var game = ClausyGameEngine()
        for index in game.plants.indices {
            let center = board.center(Double(index))
            #expect(center - board.pot / 2 > 0)
            #expect(center + board.pot / 2 < size.width)
            for side in [-0.5, 0.5] {
                game.aim(at: board.lane(at: center + side * board.pot))
                #expect(game.selected == index)
            }
        }
        #expect(GardenLayout(.zero).lane(at: 0) == 2.5)
    }

    @Test func sharedAssetsArePlayable() throws {
        for clip in GardenAudio.Clip.allCases {
            let url = try #require(Bundle.main.url(forResource: clip.rawValue, withExtension: "mp3"))
            let player = try AVAudioPlayer(contentsOf: url)
            #expect(player.duration > 0.1)
        }
        let sprites = ["meadow", "hills", "title", "rainbow", "clausy", "happy", "pot", "sprout", "drop", "spark"]
        for name in sprites + (0..<6).map({ "flower\($0)" }) {
            #expect(UIImage(named: name + ".webp") != nil)
        }
    }
}
