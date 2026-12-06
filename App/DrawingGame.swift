import SwiftUI
import Combine
#if canImport(MatchupCore)
import MatchupCore
#endif

private struct Stroke {
    var points: [CGPoint]
    var color: Color
    var width: CGFloat
}

private struct Sketch: View {
    let strokes: [Stroke]

    var body: some View {
        Canvas { context, size in
            for stroke in strokes {
                guard let first = stroke.points.first else { continue }
                func point(_ value: CGPoint) -> CGPoint {
                    CGPoint(x: value.x * size.width, y: value.y * size.height)
                }
                if stroke.points.count == 1 {
                    let center = point(first)
                    let radius = stroke.width / 2
                    let dot = CGRect(x: center.x - radius, y: center.y - radius,
                                     width: stroke.width, height: stroke.width)
                    context.fill(Path(ellipseIn: dot), with: .color(stroke.color))
                } else {
                    var path = Path()
                    path.move(to: point(first))
                    for location in stroke.points.dropFirst() { path.addLine(to: point(location)) }
                    context.stroke(path, with: .color(stroke.color),
                                   style: StrokeStyle(lineWidth: stroke.width, lineCap: .round, lineJoin: .round))
                }
            }
        }
        .aspectRatio(1.45, contentMode: .fit)
        .background(.white, in: RoundedRectangle(cornerRadius: 16))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .accessibilityLabel("Drawing canvas")
    }
}

struct DrawingGame: View {
    let game: Game
    let names: [String]
    let update: (Player, [Int], Outcome) -> Void

    private enum Stage { case ready, drawing, handoff, guessing, study, partnerDrawing, judging, feedback }
    private static let prompts = [
        "Kite", "Sailboat", "Umbrella", "Octopus", "Bicycle", "Cactus", "Snowman", "Butterfly",
        "Rainbow", "Castle", "Turtle", "Guitar", "Lantern", "Rocket", "Mushroom", "Telescope",
        "Waterfall", "Campfire", "Penguin", "Hot-air balloon", "Headphones", "Pineapple", "Jellyfish"
    ]
    private let timer = Timer.publish(every: 0.2, on: .main, in: .common).autoconnect()
    @State private var stage: Stage = .ready
    @State private var artist: Player = .one
    @State private var points = [0, 0]
    @State private var deck = DrawingGame.prompts.shuffled()
    @State private var choices: [String] = []
    @State private var strokes: [Stroke] = []
    @State private var reference: [Stroke] = []
    @State private var inProgress = false
    @State private var pen = ink
    @State private var width: CGFloat = 6
    @State private var deadline: ContinuousClock.Instant?
    @State private var remaining = 60
    @State private var correct = false

    private var prompt: String { deck[0] }
    private var guesser: Player { artist.opponent }
    private var guessMode: Bool { game == .drawGuess || game == .oneLine }
    private var inPlay: Player {
        switch stage {
        case .handoff, .guessing, .study, .partnerDrawing, .judging: return guesser
        default: return artist
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 13) {
            switch stage {
            case .ready:
                Text("Pass to \(names[artist.rawValue])").font(.title2.bold())
                Button("I’m ready") {
                    stage = .drawing
                    if game == .pictionary { deadline = .now.advanced(by: .seconds(60)) }
                }
                .buttonStyle(.borderedProminent)
            case .drawing, .partnerDrawing:
                drawing
            case .handoff:
                Text("Pass to \(names[guesser.rawValue])").font(.title2.bold())
                Button("I have the device") {
                    if guessMode { stage = .guessing }
                    else if game == .copyDrawing { stage = .study }
                    else { stage = .partnerDrawing }
                }
                .buttonStyle(.borderedProminent)
            case .study:
                Text("Study the original").font(.title2.bold())
                Sketch(strokes: reference)
                Button("Hide and draw") { stage = .partnerDrawing }.buttonStyle(.borderedProminent)
            case .guessing:
                Text("What did they draw?").font(.title2.bold())
                Sketch(strokes: reference)
                ForEach(choices, id: \.self) { choice in
                    Button(choice) {
                        correct = choice == prompt
                        if correct { points[guesser.rawValue] += 1 }
                        stage = .feedback
                        update(guesser, points, .playing)
                    }
                    .buttonStyle(.bordered)
                }
            case .feedback:
                Text(correct ? "You got it!" : "The answer was \(prompt).").font(.title2.bold())
                Button(artist == .two ? "See results" : "Swap roles", action: finishRound)
                    .buttonStyle(.borderedProminent)
            case .judging:
                if game == .copyDrawing {
                    Text("Original").font(.headline)
                    Sketch(strokes: reference)
                }
                Text(game == .copyDrawing ? "Copy" : "Finished drawing").font(.headline)
                Sketch(strokes: game == .copyDrawing ? strokes : reference + strokes)
                Text("Agree on a score").font(.headline)
                HStack {
                    ForEach(0...3, id: \.self) { score in
                        Button("\(score)") {
                            points[guesser.rawValue] = score
                            finishRound()
                        }
                        .buttonStyle(.bordered)
                    }
                }
            }
        }
        .controlSize(.large)
        .tint(violet)
        .frame(maxWidth: .infinity, alignment: .leading)
        .onChange(of: inPlay) { _, player in update(player, points, .playing) }
        .onReceive(timer) { _ in
            guard let deadline else { return }
            let duration = ContinuousClock.now.duration(to: deadline)
            if duration <= .zero {
                finishRound()
            } else {
                remaining = Int(duration.components.seconds) + 1
            }
        }
    }

    private var drawing: some View {
        VStack(alignment: .leading, spacing: 12) {
            if game == .pictionary {
                Text("\(remaining)s remaining").font(.headline.monospacedDigit())
            }
            if guessMode || game == .pictionary {
                Text("Draw: \(prompt)").font(.title2.bold())
            } else {
                Text(stage == .drawing ? "Make a sketch for your partner" : "Your turn to draw")
                    .font(.title2.bold())
            }
            GeometryReader { geometry in
                Sketch(strokes: (game == .completeDrawing && stage == .partnerDrawing ? reference : []) + strokes)
                    .gesture(DragGesture(minimumDistance: 0)
                        .onChanged { value in
                            let location = CGPoint(
                                x: min(1, max(0, value.location.x / geometry.size.width)),
                                y: min(1, max(0, value.location.y / geometry.size.height))
                            )
                            if inProgress {
                                strokes[strokes.count - 1].points.append(location)
                            } else if game != .oneLine || strokes.isEmpty {
                                strokes.append(Stroke(points: [location], color: pen, width: width))
                                inProgress = true
                            }
                        }
                        .onEnded { _ in inProgress = false })
                    .accessibilityHint("Drag to draw")
            }
            .aspectRatio(1.45, contentMode: .fit)
            HStack {
                swatch(ink, label: "Ink")
                swatch(violet, label: "Purple")
                swatch(coral, label: "Pink")
                swatch(Color(red: 0.04, green: 0.47, blue: 0.41), label: "Teal")
                Spacer()
                Menu {
                    Button("Fine") { width = 3 }
                    Button("Medium") { width = 6 }
                    Button("Bold") { width = 12 }
                } label: {
                    Image(systemName: "paintbrush").frame(width: 44, height: 44)
                }
                .accessibilityLabel("Brush size")
            }
            HStack {
                Button("Undo") {
                    if !strokes.isEmpty { strokes.removeLast() }
                    inProgress = false
                }.disabled(strokes.isEmpty)
                Button("Clear", action: clear).disabled(strokes.isEmpty)
                Spacer()
                if game == .pictionary {
                    Button("Skip", action: nextPrompt)
                    Button("Got it!") {
                        guard let deadline, ContinuousClock.now < deadline else { return }
                        points[artist.rawValue] += 1
                        update(artist, points, .playing)
                        nextPrompt()
                    }.buttonStyle(.borderedProminent)
                } else {
                    Button("Done") {
                        if stage == .partnerDrawing { stage = .judging }
                        else {
                            reference = strokes
                            clear()
                            choices = ([prompt] + Array(deck.dropFirst().prefix(3))).shuffled()
                            stage = .handoff
                        }
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(strokes.isEmpty)
                }
            }
            .controlSize(.regular)
        }
    }

    private func swatch(_ color: Color, label: String) -> some View {
        Button { pen = color } label: {
            Circle().fill(color).frame(width: 24, height: 24)
                .padding(4)
                .overlay { Circle().strokeBorder(pen == color ? Color.primary : Color.clear, lineWidth: 2) }
                .frame(minWidth: 44, minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
        .accessibilityAddTraits(pen == color ? .isSelected : [])
    }

    private func clear() {
        strokes = []
        inProgress = false
    }

    private func nextPrompt() {
        let previous = deck.removeFirst()
        deck.append(previous)
        clear()
    }

    private func finishRound() {
        deadline = nil
        if artist == .one {
            artist = .two
            stage = .ready
            reference = []
            remaining = 60
            nextPrompt()
            update(artist, points, .playing)
        } else {
            let outcome: Outcome = points[0] == points[1] ? .draw : .won(points[0] > points[1] ? .one : .two)
            update(inPlay, points, outcome)
        }
    }
}
