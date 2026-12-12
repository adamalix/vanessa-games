@testable import ClausyTheCloud
import SharedGameEngine
import SnapshotTesting
import SwiftUI
import Testing

@MainActor
@Suite(.serialized)
struct ContentViewSnapshotTests {
    // Rendering the host window rasterizes text at the host simulator's screen scale.
    // Draw the frozen garden directly at one pixel per point using the requested device's insets.
    private func check(
        _ device: ViewImageConfig,
        game: ClausyGameEngine = ClausyGameEngine(),
        dark: Bool = false,
        largeText: Bool = false,
        testName: String = #function,
        line: UInt = #line
    ) {
        guard let size = device.size else {
            Issue.record("The snapshot needs a device with a fixed size.")
            return
        }
        let insets = device.safeArea
        let scene = ContentView(gameEngine: game)
            .safeAreaPadding(
                EdgeInsets(top: insets.top, leading: insets.left, bottom: insets.bottom, trailing: insets.right)
            )
            .frame(width: size.width, height: size.height)
            .defaultAppStorage(UserDefaults(suiteName: "ClausySnapshotTests") ?? .standard)
            .environment(\.displayScale, 1)
            .environment(\.colorScheme, dark ? .dark : .light)
            .environment(\.sizeCategory, largeText ? .accessibilityExtraExtraExtraLarge : .large)

        let renderer = ImageRenderer(content: scene)
        renderer.scale = 1
        guard let image = renderer.uiImage else {
            Issue.record("Could not render the garden.")
            return
        }
        assertSnapshot(of: image, as: .image(scale: 1), testName: testName, line: line)
    }

    @Test func testContentViewiPhone13() {
        check(.iPhone13)
    }

    @Test func testContentViewiPhone13Pro() {
        check(.iPhone13Pro)
    }

    @Test func testContentViewiPhone13ProMax() {
        check(.iPhone13ProMax)
    }

    @Test func testContentViewiPadPro11() {
        check(.iPadPro11)
    }

    @Test func testContentViewiPadPro12_9() {
        check(.iPadPro12_9)
    }

    @Test func testContentViewiPadMini() {
        check(.iPadMini)
    }

    @Test func testWinScreeniPhone13() {
        check(.iPhone13, game: createWinStateGameEngine())
    }

    @Test func testWinScreeniPadPro11() {
        check(.iPadPro11, game: createWinStateGameEngine())
    }

    @Test func testGameWithRainDropsiPhone13() {
        check(.iPhone13, game: createGameEngineWithRain())
    }

    @Test func testGameWithGrownPlantsiPhone13() {
        check(.iPhone13, game: createGameEngineWithGrownPlants())
    }

    @Test func testContentViewDarkModeiPhone13() {
        check(.iPhone13, dark: true)
    }

    @Test func testContentViewDarkModeiPadPro11() {
        check(.iPadPro11, dark: true)
    }

    @Test func testWinScreenDarkModeiPhone13() {
        check(.iPhone13, game: createWinStateGameEngine(), dark: true)
    }

    @Test func testGameWithRainDarkModeiPhone13() {
        check(.iPhone13, game: createGameEngineWithRain(), dark: true)
    }

    @Test func testContentViewLandscapeiPhone13() {
        check(.iPhone13(.landscape))
    }

    @Test func testContentViewLandscapeiPadPro11() {
        check(.iPadPro11(.landscape))
    }

    @Test func testContentViewDarkModeLandscapeiPhone13() {
        check(.iPhone13(.landscape), dark: true)
    }

    @Test func testContentViewLargeTextiPhone13() {
        check(.iPhone13, largeText: true)
    }

    @Test func testWinScreenLargeTextiPhone13() {
        check(.iPhone13, game: createWinStateGameEngine(), largeText: true)
    }

    @Test func testContentViewLargeTextDarkModeiPhone13() {
        check(.iPhone13, dark: true, largeText: true)
    }

    @Test func testContentViewFullAccessibilityiPadPro11() {
        check(.iPadPro11, dark: true, largeText: true)
    }

    private func createWinStateGameEngine() -> ClausyGameEngine {
        var engine = ClausyGameEngine()
        for index in engine.plants.indices {
            engine.aim(at: Double(index))
            engine.run(seconds: 3)
        }
        return engine
    }

    private func createGameEngineWithRain() -> ClausyGameEngine {
        var engine = ClausyGameEngine()
        engine.aim(at: 0)
        engine.run(seconds: 0.8)
        return engine
    }

    private func createGameEngineWithGrownPlants() -> ClausyGameEngine {
        var engine = ClausyGameEngine()
        for index in 1...4 {
            engine.aim(at: Double(index))
            engine.run(seconds: index == 4 ? 1.6 : 3)
        }
        return engine
    }
}
