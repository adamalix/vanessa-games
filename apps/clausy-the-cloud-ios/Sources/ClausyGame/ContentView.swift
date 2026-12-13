import SharedGameEngine
import SwiftUI

public struct ContentView: View {
    @Environment(\.scenePhase) private var phase
    @AppStorage("clausy.music") private var music = true
    @AppStorage("clausy.sound") private var sound = true
    @State private var game: ClausyGameEngine
    @State private var clock = DisplayClock()
    @State private var audio = GardenAudio()
    @GestureState private var dragging = false
    private let animated: Bool

    public init() {
        self.init(gameEngine: nil)
    }

    init(gameEngine: ClausyGameEngine?) {
        _game = State(initialValue: gameEngine ?? ClausyGameEngine())
        animated = gameEngine == nil
    }

    public var body: some View {
        GeometryReader { safe in
            GeometryReader { screen in
                let board = GardenLayout(screen.size)
                ZStack {
                    (board.width < board.height ? GardenArt.hills : GardenArt.meadow)
                        .resizable()
                        .accessibilityHidden(true)
                    GardenCanvas(board: board, game: game)
                        .contentShape(Rectangle())
                        .gesture(steering(on: board))
                        .accessibilityRepresentation { pots(on: board) }
                    controls(board, insets: safe.safeAreaInsets)
                    if game.gameWon {
                        Victory(board: board) { game = ClausyGameEngine() }
                    } else {
                        Hint(board: board, bottom: safe.safeAreaInsets.bottom, message: hint)
                            .allowsHitTesting(false)
                    }
                }
            }
            .ignoresSafeArea()
        }
        .statusBarHidden()
        .buttonStyle(.plain)
        .foregroundStyle(Color.ink)
        .sensoryFeedback(.impact(weight: .light), trigger: game.blooms) { old, new in new > old }
        .task {
            guard animated else { return }
            await audio.load()
            if !Task.isCancelled && phase == .active { audio.resume(music: music) }
        }
        .onChange(of: phase, initial: true) { _, current in
            guard animated else { return }
            if current == .active {
                audio.resume(music: music)
                clock.start { delta in
                    let before = game.blooms
                    game.advance(by: delta)
                    if game.blooms > before && sound { audio.play(game.gameWon ? .cheer : .bloom) }
                }
            } else {
                stop()
            }
        }
        .onDisappear { stop() }
        .onChange(of: dragging) { _, active in
            clock.tracking(active)
            if !active, let selected = game.selected { game.aim(at: Double(selected)) }
        }
    }

    private var hint: String {
        guard let selected = game.selected else { return "Tap a pot or drag Clausy" }
        return game.plants[selected].growth == 1 ? "Pick another sprout!" : "Watch it grow!"
    }

    @ViewBuilder private func pots(on board: GardenLayout) -> some View {
        if !game.gameWon {
            HStack(spacing: 0) {
                ForEach(game.plants.indices, id: \.self) { index in
                    Button {
                        steer(Double(index), dragging: false)
                    } label: {
                        Color.clear.frame(width: board.spacing, height: max(44, board.pot * 1.25))
                    }
                    .accessibilityLabel("Water pot \(index + 1)")
                    .accessibilityValue(game.plants[index].growth == 1 ? "In bloom" : "Sprout")
                    .accessibilityAddTraits(game.selected == index ? .isSelected : [])
                }
            }
            .position(x: board.width / 2, y: board.base - board.pot / 2)
            .frame(width: board.width, height: board.height)
        }
    }

    private func steering(on board: GardenLayout) -> some Gesture {
        DragGesture(minimumDistance: 0)
            .updating($dragging) { _, active, _ in active = true }
            .onChanged { event in
                steer(board.lane(at: event.location.x), dragging: event.translation != .zero)
            }
            .onEnded { event in steer(board.lane(at: event.location.x), dragging: false) }
    }

    private func steer(_ lane: Double, dragging: Bool) {
        guard !game.gameWon else { return }
        let previous = game.selected
        game.aim(at: lane, dragging: dragging)
        if !dragging {
            audio.start(music: music, sound: sound)
            if sound && previous != game.selected { audio.play(.water) }
        }
    }

    private func stop() {
        clock.stop()
        audio.pause()
    }

    private func controls(_ board: GardenLayout, insets: EdgeInsets) -> some View {
        let size = max(44, min(board.width * 0.07, board.height * 0.072, 66))
        let margin = max(10, board.width * 0.025)
        return ZStack(alignment: .top) {
            HStack(alignment: .top) {
                GardenArt.title.resizable().scaledToFit()
                    .frame(width: min(board.width * 0.29, board.height * 0.25, 238))
                    .rotationEffect(.degrees(-5))
                    .accessibilityLabel("Clausy the Cloud")
                    .allowsHitTesting(false)
                Spacer()
                HStack(spacing: max(6, board.width * 0.01)) {
                    audioButton("Music", icon: "music.note", enabled: $music, size: size)
                    audioButton("Sound effects", icon: "speaker.wave.2.fill", enabled: $sound, size: size) {
                        if sound { audio.play(.water) }
                    }
                }
            }
            HStack(spacing: size * 0.12) {
                GardenArt.flowers[0].resizable().frame(width: size * 0.7, height: size * 0.7)
                Text("\(game.blooms) / 6")
                    .font(.system(size: size * 0.45, weight: .heavy, design: .rounded))
                    .monospacedDigit()
            }
            .padding(.leading, size * 0.16)
            .padding(.trailing, size * 0.27)
            .frame(height: size)
            .bubble()
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("\(game.blooms) of 6 flowers in bloom")
            .allowsHitTesting(false)
        }
        .padding(.top, max(insets.top, board.height * 0.029))
        .padding(.leading, max(margin, insets.leading))
        .padding(.trailing, max(margin, insets.trailing))
        .frame(maxHeight: .infinity, alignment: .top)
    }

    private func audioButton(
        _ label: String,
        icon: String,
        enabled: Binding<Bool>,
        size: Double,
        preview: @escaping () -> Void = {}
    ) -> some View {
        Button {
            enabled.wrappedValue.toggle()
            audio.start(music: music, sound: sound)
            preview()
        } label: {
            Image(systemName: icon)
                .font(.system(size: size * 0.45, weight: .bold))
                .opacity(enabled.wrappedValue ? 1 : 0.6)
                .frame(width: size, height: size)
                .overlay {
                    if !enabled.wrappedValue {
                        Capsule().fill(.red).frame(width: size * 0.67, height: 3).rotationEffect(.degrees(45))
                    }
                }
                .bubble()
        }
        .accessibilityLabel(label)
        .accessibilityValue(enabled.wrappedValue ? "On" : "Off")
    }
}

private struct Hint: View {
    let board: GardenLayout
    let bottom: Double
    let message: String

    var body: some View {
        let compact = board.height < 500
        let size = compact ? 14 : max(16, min(board.width * 0.046, board.height * 0.03, 26))
        Label(message, systemImage: "hand.tap.fill")
            .font(.system(size: size, weight: .bold, design: .rounded))
            .lineLimit(1)
            .minimumScaleFactor(0.75)
            .padding(.horizontal, size)
            .padding(.vertical, size * (compact ? 0.54 : 0.73))
            .bubble()
            .padding(.bottom, compact ? max(10, bottom) : max(board.height * 0.04, bottom + 10))
            .frame(maxHeight: .infinity, alignment: .bottom)
    }
}

private struct Victory: View {
    let board: GardenLayout
    let replay: () -> Void

    var body: some View {
        let size = min(board.width * 0.09, board.height * 0.06, 64)
        VStack(spacing: 0) {
            GardenArt.rainbow.resizable().scaledToFit().frame(width: size * (board.height < 500 ? 4 : 5))
                .accessibilityHidden(true)
            Text("Garden in bloom!")
                .font(.system(size: size, weight: .black, design: .rounded))
                .foregroundStyle(.white)
                .shadow(color: .ink, radius: 1, y: 3)
                .shadow(color: .ink, radius: 2)
                .padding(.top, -size * 0.5)
                .padding(.bottom, size * 0.3)
            Button(action: replay) {
                Label("Play again", systemImage: "arrow.counterclockwise")
                    .font(.system(size: max(18, size * 0.5), weight: .heavy, design: .rounded))
                    .padding(.horizontal, size * 0.6)
                    .frame(height: max(44, size * 1.25))
                    .bubble(gold: true)
            }
        }
        .padding(.top, board.height * (board.width < board.height ? 0.2 : 0.14))
        .frame(maxHeight: .infinity, alignment: .top)
    }
}

private extension Color {
    static let ink = Color(red: 0.13, green: 0.22, blue: 0.46)
}

private extension View {
    func bubble(gold: Bool = false) -> some View {
        let fill =
            gold
            ? [Color(red: 1, green: 0.95, blue: 0.51), .yellow] : [Color.white, Color(red: 0.92, green: 0.97, blue: 1)]
        return background {
            Capsule().fill(Color.ink.opacity(0.22)).offset(y: 6)
            Capsule().fill(Color.ink).offset(y: 3)
            Capsule().fill(gold ? Color.orange : Color(red: 0.75, green: 0.87, blue: 0.98))
            Capsule().fill(LinearGradient(colors: fill, startPoint: .top, endPoint: .bottom))
                .padding(.bottom, 5)
            Capsule().strokeBorder(Color.ink, lineWidth: 2.5)
        }
    }
}

#Preview {
    ContentView()
}
