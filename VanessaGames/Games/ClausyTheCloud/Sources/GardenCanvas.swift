import SharedGameEngine
import SwiftUI

enum GardenArt {
    static let meadow = load("meadow")
    static let hills = load("hills")
    static let title = load("title")
    static let rainbow = load("rainbow")
    static let cloud = load("clausy")
    static let happy = load("happy")
    static let pot = load("pot")
    static let sprout = load("sprout")
    static let drop = load("drop")
    static let spark = load("spark")
    static let flowers = (0..<ClausyGameEngine.potCount).map { load("flower\($0)") }

    private static func load(_ name: String) -> Image {
        guard let sprite = UIImage(named: name + ".webp") else {
            assertionFailure("Missing garden artwork: \(name)")
            return Image(systemName: "photo")
        }
        return Image(uiImage: sprite)
    }
}

struct GardenLayout {
    let width: Double
    let height: Double
    let spacing: Double
    let pot: Double
    let size: Double
    let base: Double

    init(_ bounds: CGSize) {
        width = bounds.width
        height = bounds.height
        spacing = min(width * 0.155, height * 0.25, 212)
        pot = min(spacing * 0.88, height * 0.16)
        size = min(width * 0.42, height * 0.335, 336)
        base = height * (width < height ? 0.8 : 0.82)
    }

    func center(_ lane: Double) -> Double {
        width / 2 + (lane - ClausyGameEngine.middle) * spacing
    }

    func lane(at point: Double) -> Double {
        guard spacing > 0 else { return ClausyGameEngine.middle }
        return ClausyGameEngine.middle + (point - width / 2) / spacing
    }

    func tip(_ index: Int, growth: Double) -> Double {
        base - pot * 0.87 - growth * height * (index.isMultiple(of: 2) ? 0.119 : 0.145)
    }
}

/// The background and controls are separate views. Canvas only redraws moving actors.
struct GardenCanvas: View {
    let board: GardenLayout
    let game: ClausyGameEngine
    @Environment(\.accessibilityReduceMotion) private var reduced
    private var idle: Double { reduced ? 0 : game.time }

    var body: some View {
        Canvas { context, _ in
            for index in game.plants.indices {
                plant(index, in: context)
            }
            if !game.gameWon { cloud(in: context) }
        }
    }

    private func plant(_ index: Int, in context: GraphicsContext) {
        let plant = game.plants[index]
        let growth = plant.growth
        let pot = board.pot
        let center = board.center(Double(index))
        let base = board.base
        let soil = base - pot * 0.63
        let tip = board.tip(index, growth: growth)
        let stem = soil - tip
        let swing = sin(idle * 2.6 + Double(index) * 2) * pot * 0.025
        let since = game.time - plant.bloomedAt
        context.oval(center, base, pot * 0.63, pot * 0.109, Color(red: 0.22, green: 0.4, blue: 0.1).opacity(0.27))
        if game.selected == index && growth < 1 {
            highlight(center, soil, tip, in: context)
        }
        context.sprite(GardenArt.pot, center, base - pot * 0.4, pot)
        var stalk = Path()
        stalk.move(to: CGPoint(x: center, y: soil))
        stalk.addLine(to: CGPoint(x: center + swing, y: tip))
        context.stroke(
            stalk,
            with: .color(Color(red: 0.1, green: 0.42, blue: 0.24)),
            style: StrokeStyle(lineWidth: pot * 0.084, lineCap: .round)
        )
        context.stroke(
            stalk,
            with: .color(Color(red: 0.47, green: 0.81, blue: 0.21)),
            style: StrokeStyle(lineWidth: pot * 0.036, lineCap: .round)
        )
        let leaf = pot * (0.8 + 0.058 * sin(Double(index * 4)))
        context.sprite(GardenArt.sprout, center + swing * 0.5, soil - stem * 0.36 - leaf * 0.18, leaf, swing / pot * 3)
        if growth > 0.35 {
            context.sprite(
                GardenArt.sprout,
                center + swing * 0.75,
                soil - stem * 0.62,
                pot * min(0.57, (growth - 0.35) * 2),
                -0.16
            )
        }
        let pop = reduced || since < 0 ? 0 : 0.22 * exp(-6 * since) * sin(19 * since)
        context.sprite(GardenArt.flowers[index], center + swing, tip, pot * (growth * 0.92 + pop), swing / pot * 2)
        if since >= 0 && since < 0.85 && !reduced {
            for particle in 0..<9 {
                let angle = Double(particle) * .pi * 2 / 9
                let distance = pot * (0.42 + since * 0.68)
                let point = center + cos(angle) * distance
                let level = tip + sin(angle) * distance - since * pot * 0.4
                context.sprite(GardenArt.spark, point, level, pot * 0.23 * (1 - since / 0.85), since)
            }
        }
    }

    private func highlight(_ center: Double, _ soil: Double, _ tip: Double, in context: GraphicsContext) {
        let pot = board.pot
        let radius = pot * 1.05
        let glow = Color(red: 1, green: 0.98, blue: 0.64)
        let rect = CGRect(x: center - radius, y: soil - radius, width: radius * 2, height: radius * 2)
        context.fill(
            Path(rect),
            with: .radialGradient(
                Gradient(colors: [glow, glow.opacity(0)]),
                center: CGPoint(x: center, y: soil),
                startRadius: 0,
                endRadius: radius
            )
        )
        context.oval(center, board.base, pot * 0.59, pot * 0.091, glow)
        if game.watering > ClausyGameEngine.fallTime {
            for index in 0..<4 {
                let phase = (game.time * 3.1 + Double(index) * 0.25).truncatingRemainder(dividingBy: 1)
                let point = center + pot * (index.isMultiple(of: 2) ? 1 : -1) * phase * 0.34
                let size = pot * 0.044 * (1 - phase)
                context.oval(point, tip - pot * 0.4 * phase * (1 - phase), size, size, .white)
            }
        }
    }

    private func cloud(in context: GraphicsContext) {
        let size = board.size
        let center = min(board.width - size * 0.51, max(size * 0.51, board.center(game.cloud)))
        let level = board.height * 0.295 + sin(idle * 2.3) * size * 0.023
        let plant = game.selected.map { game.plants[$0] }
        if plant?.growth != 1 { rain(from: center, level: level + size * 0.235, in: context) }
        let celebrating = plant.map { game.time - $0.bloomedAt < 0.8 && $0.growth == 1 } ?? false
        let blink = idle.truncatingRemainder(dividingBy: 4.2) > 4.05
        let tilt = min(0.13, max(-0.13, (game.destination - game.cloud) * 0.14))
        context.sprite(
            celebrating || blink ? GardenArt.happy : GardenArt.cloud,
            center,
            level,
            size,
            reduced ? 0 : tilt
        )
        for side in [-1.0, 1.0] {
            let pulse = sin(idle * 3 + side) * 0.014
            context.sprite(
                GardenArt.spark,
                center + side * size * 0.514,
                level - size * (side < 0 ? 0.142 : 0.193),
                size * (0.092 + pulse)
            )
            context.sprite(
                GardenArt.spark,
                center + side * size * 0.59,
                level - size * (side < 0 ? 0.062 : 0.107),
                size * (0.046 - pulse)
            )
        }
    }

    // Derive each drop's position from its phase instead of allocating a new drop every frame.
    private func rain(from center: Double, level: Double, in context: GraphicsContext) {
        let preview = game.selected == nil
        let end = game.selected.map { board.tip($0, growth: game.plants[$0].growth) } ?? level + board.height * 0.224
        let duration = preview ? 1.15 : ClausyGameEngine.fallTime
        let count = preview ? 12 : 16
        let time = preview ? idle + duration : game.watering
        for index in 0..<count {
            let phase = (time / duration + Double(index) / Double(count)).truncatingRemainder(dividingBy: 1)
            guard phase * duration <= time else { continue }
            let spread = sin(Double(index) * 23.4) * board.size * 0.245
            let target = game.selected.map { board.center(Double($0)) + spread * 0.24 } ?? center + spread * 0.9
            let start = center + spread
            var drop = context
            drop.opacity = min(1, (1 - phase) * (preview ? 1.65 : 7))
            let point = start + (target - start) * phase
            let altitude = level + (end - level) * (phase * 0.64 + phase * phase * 0.36)
            let size = board.size * (0.033 + 0.014 * Double(index % 3))
            drop.sprite(GardenArt.drop, point, altitude, size, (start - target) / (end - level) * 0.66)
        }
    }
}

private extension GraphicsContext {
    func sprite(_ image: Image, _ center: Double, _ level: Double, _ width: Double, _ angle: Double = 0) {
        guard width > 0 else { return }
        var context = self
        let resolved = context.resolve(image)
        let height = width * resolved.size.height / resolved.size.width
        context.translateBy(x: center, y: level)
        context.rotate(by: .radians(angle))
        context.draw(resolved, in: CGRect(x: -width / 2, y: -height / 2, width: width, height: height))
    }

    func oval(_ center: Double, _ level: Double, _ radius: Double, _ rise: Double, _ color: Color) {
        let rect = CGRect(x: center - radius, y: level - rise, width: radius * 2, height: rise * 2)
        fill(Path(ellipseIn: rect), with: .color(color))
    }
}
