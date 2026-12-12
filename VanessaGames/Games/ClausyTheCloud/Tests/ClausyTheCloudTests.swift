import SharedGameEngine
import Testing

extension ClausyGameEngine {
    mutating func run(seconds: Double, frequency: Int = 60) {
        for _ in 0..<Int((seconds * Double(frequency)).rounded()) {
            advance(by: 1 / Double(frequency))
        }
    }
}

struct ClausyTheCloudTests {
    @Test func gardenWaitsForInput() {
        var game = ClausyGameEngine()
        game.run(seconds: 10)
        #expect(game.cloud == 2.5)
        #expect(game.selected == nil)
        #expect(game.plants.count == 6)
        #expect(game.plants.allSatisfy { $0.growth == 0 })
        #expect(!game.gameWon)
    }

    @Test func tapAndDrag() {
        var game = ClausyGameEngine()
        game.aim(at: 4.4, dragging: true)
        #expect(game.selected == 4)
        #expect(game.destination == 4.4)
        game.advance(by: 1 / 60)
        #expect(game.cloud > 2.5 && game.cloud < 4.4)
        game.aim(at: 4.4)
        game.run(seconds: 1)
        #expect(abs(game.cloud - 4) < 0.00001)
        #expect(game.plants[4].growth > 0)
        #expect(game.plants[5].growth == 0)
    }

    @Test func growthStartsAfterTheFirstDropsArrive() {
        var game = ClausyGameEngine()
        game.aim(at: 0)
        game.run(seconds: 0.45)
        #expect(game.plants[0].growth == 0)
        game.advance(by: 0.02)
        #expect(abs(game.plants[0].growth - 0.01 / 2.1) < 1e-9)
    }

    @Test func progressIsKeptWhenMovingAway() {
        var game = ClausyGameEngine()
        game.aim(at: 0)
        game.run(seconds: 1.5)
        let saved = game.plants[0].growth
        game.aim(at: 5)
        game.run(seconds: 1.5)
        #expect(saved == game.plants[0].growth)
        #expect(saved == game.plants[5].growth)
        game.aim(at: 0)
        game.run(seconds: 1.6)
        #expect(game.blooms == 1)
        #expect(game.plants[0].growth == 1)
        #expect(game.plants[5].growth == saved)
    }

    @Test func eachFlowerOnlyCountsOnce() {
        var game = ClausyGameEngine()
        for index in [5, 3, 1, 2, 4, 0] {
            #expect(!game.gameWon)
            game.aim(at: Double(index))
            game.run(seconds: 3)
            let blooms = game.blooms
            game.aim(at: Double(index))
            game.run(seconds: 3)
            #expect(game.blooms == blooms)
        }
        #expect(game.gameWon)
        #expect(game.blooms == 6)
        #expect(game.plants.allSatisfy { $0.growth == 1 })
        game.aim(at: 5)
        #expect(game.selected == 0)
        game = ClausyGameEngine()
        #expect(game.blooms == 0)
        #expect(game.selected == nil)
        #expect(game.time == 0)
        #expect(game.watering == 0)
    }
}
