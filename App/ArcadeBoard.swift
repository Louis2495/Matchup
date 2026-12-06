import SwiftUI
import UIKit
import Combine
#if canImport(MatchupCore)
import MatchupCore
#endif

struct ArcadeBoard: View {
    let game: Game
    let update: (Player, [Int], Outcome) -> Void
    @State private var table: Arcade
    @State private var paused = false
    @State private var pull: Vector?
    @State private var origin: Vector?
    @State private var activeFinger: ObjectIdentifier?
    @State private var owners: [ObjectIdentifier: Player] = [:]
    @State private var lastTick: ContinuousClock.Instant?
    @Environment(\.scenePhase) private var scenePhase
    private let ticks = Timer.publish(every: 1.0 / 60.0, on: .main, in: .common).autoconnect()

    init(game: Game, update: @escaping (Player, [Int], Outcome) -> Void) {
        self.game = game
        self.update = update
        let mode: ArcadeMode = switch game {
        case .pong: .pong
        case .airHockey: .hockey
        case .miniGolf: .golf
        default: .pool
        }
        _table = State(initialValue: Arcade(mode))
    }

    private var duel: Bool { table.mode == .hockey || table.mode == .pong }

    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Text(status).font(.subheadline.bold())
                Spacer()
                Button(paused ? "Resume" : "Pause", systemImage: paused ? "play.fill" : "pause.fill") {
                    paused.toggle()
                    lastTick = nil
                    clearTouches()
                }.buttonStyle(.bordered)
            }
            Canvas { context, size in
                let scale = size.width / 320
                scenery(context, size: size, scale: scale)
                for ball in table.balls { drawBall(ball, context: context, scale: scale) }
                if let pull, let cue = table.balls.first(where: { $0.id == 0 }) {
                    var path = Path()
                    path.move(to: point(cue.position, scale))
                    path.addLine(to: point(cue.position - pull.limited(to: 95), scale))
                    context.stroke(path, with: .color(lemon), style: StrokeStyle(lineWidth: 3, dash: [5, 5]))
                }
            }
            .aspectRatio(2.0 / 3.0, contentMode: .fit)
            .background(duel ? night : Color(red: 0.08, green: 0.44, blue: 0.35))
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .overlay {
                TouchSurface(onTouch: touch)
                    .accessibilityHidden(true)
            }
            .overlay {
                if paused {
                    Text("Paused").font(.title.bold()).padding(18)
                        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 17))
                        .allowsHitTesting(false)
                }
            }
            .accessibilityLabel(status)
            .frame(maxWidth: 330)
            if duel && table.serving {
                Button("Serve") {
                    table.serve(verticalSign: Bool.random() ? 1 : -1, horizontal: Double.random(in: -95...95))
                }.buttonStyle(.borderedProminent).disabled(paused)
            }
            if !duel && table.aiming && !paused {
                HStack {
                    Button("Aim left") { adjustAim(-0.19) }
                    Button("Aim right") { adjustAim(0.19) }
                    Button("Shoot") {
                        if table.shoot(pull: pull ?? Vector(0, 55)) { pull = nil; refresh() }
                    }
                }.buttonStyle(.bordered)
            }
        }
        .tint(violet)
        .onReceive(ticks) { _ in
            let now = ContinuousClock.now
            guard !paused, !(duel ? table.serving : table.aiming) else { lastTick = nil; return }
            let elapsed = lastTick.map { $0.duration(to: now).components }
            lastTick = now
            let dt = min(0.05, elapsed.map { Double($0.seconds) + Double($0.attoseconds) / 1e18 } ?? (1 / 60))
            let previousScore = table.scores
            let previousTurn = table.turn
            let previousAiming = table.aiming
            for _ in 0..<4 { table.step(dt / 4) }
            if table.outcome != .playing || table.scores != previousScore || table.turn != previousTurn || table.aiming != previousAiming {
                refresh()
            }
        }
        .onChange(of: scenePhase) { _, value in
            if value != .active { paused = true; clearTouches(); lastTick = nil }
        }
    }

    private var status: String {
        switch table.mode {
        case .hockey, .pong: return table.serving ? "First to 5" : "Drag on your half"
        case .golf: return "Hole \(min(table.hole + 1, 3)) of 3 · Fewest strokes wins"
        case .pool:
            if let stripes = table.groups[table.turn.rawValue] {
                return (stripes ? "Stripes" : "Solids") + (table.notice.isEmpty ? "" : " · " + table.notice)
            }
            return table.notice.isEmpty ? "Open table" : table.notice
        }
    }

    private func point(_ vector: Vector, _ scale: CGFloat) -> CGPoint {
        CGPoint(x: vector.x * scale, y: vector.y * scale)
    }

    private func scenery(_ context: GraphicsContext, size: CGSize, scale: CGFloat) {
        if duel {
            var line = Path()
            line.move(to: CGPoint(x: 0, y: size.height / 2))
            line.addLine(to: CGPoint(x: size.width, y: size.height / 2))
            context.stroke(line, with: .color(.white.opacity(0.35)), style: StrokeStyle(lineWidth: 2, dash: [5, 6]))
            for owner in Player.allCases {
                let handle = point(table.handles[owner.rawValue], scale)
                let width = (table.mode == .pong ? 76 : 40) * scale
                let height = (table.mode == .pong ? 14 : 40) * scale
                context.fill(Path(roundedRect: CGRect(x: handle.x - width / 2, y: handle.y - height / 2, width: width, height: height),
                                  cornerRadius: height / 2), with: .color(owner == .one ? Game.connect.color : Game.ticTacToe.color))
            }
            if table.mode == .hockey {
                for top in [0.0, 472.0] {
                    context.fill(Path(CGRect(x: 105 * scale, y: top * scale, width: 110 * scale, height: 8 * scale)), with: .color(lemon))
                }
            }
        } else if table.mode == .golf {
            for wall in table.barriers {
                let rect = CGRect(x: wall.minX * scale, y: wall.minY * scale, width: wall.width * scale, height: wall.height * scale)
                context.fill(Path(roundedRect: rect, cornerRadius: 3), with: .color(lemon))
            }
            circle(table.cup, radius: 13, paint: night, context: context, scale: scale)
        } else {
            for pocket in Arcade.pockets { circle(pocket, radius: 17, paint: night, context: context, scale: scale) }
        }
    }

    private func drawBall(_ ball: ArcadeBall, context: GraphicsContext, scale: CGFloat) {
        let palette = [lemon, Game.connect.color, coral, Game.geography.color, Game.math.color, Game.reversi.color, Game.ticTacToe.color]
        let paint: Color
        if ball.id == 0 { paint = .white }
        else if ball.id == 8 { paint = night }
        else { paint = palette[(ball.id - 1) % palette.count] }
        circle(ball.position, radius: table.radius, paint: paint, context: context, scale: scale)
        if ball.id > 8 {
            let center = point(ball.position, scale)
            context.fill(Path(CGRect(x: center.x - 6 * scale, y: center.y - 2 * scale, width: 12 * scale, height: 4 * scale)),
                         with: .color(.white))
        }
    }

    private func circle(_ location: Vector, radius: Double, paint: Color, context: GraphicsContext, scale: CGFloat) {
        context.fill(Path(ellipseIn: CGRect(x: (location.x - radius) * scale, y: (location.y - radius) * scale,
                                           width: radius * 2 * scale, height: radius * 2 * scale)), with: .color(paint))
    }

    private func touch(_ finger: ObjectIdentifier, _ position: Vector, _ phase: TouchPhase) {
        guard !paused else { return }
        if duel {
            if phase == .began {
                let player: Player = position.y >= 240 ? .one : .two
                guard !owners.values.contains(player) else { return }
                owners[finger] = player
            }
            if let player = owners[finger], phase == .began || phase == .moved {
                table.moveHandle(player, to: position)
            }
            if phase == .ended || phase == .cancelled { owners[finger] = nil }
        } else if table.aiming {
            if phase == .began && activeFinger == nil {
                activeFinger = finger
                origin = position
                pull = nil
            } else if activeFinger == finger, let origin {
                if phase == .moved { pull = position - origin }
                if phase == .ended {
                    if table.shoot(pull: position - origin) { refresh() }
                    clearTouches()
                }
                if phase == .cancelled { clearTouches() }
            }
        }
    }

    private func adjustAim(_ angle: Double) {
        let previous = pull ?? Vector(0, 55)
        pull = Vector(previous.x * cos(angle) - previous.y * sin(angle),
                      previous.x * sin(angle) + previous.y * cos(angle))
    }

    private func clearTouches() {
        activeFinger = nil
        owners = [:]
        origin = nil
        pull = nil
    }

    private func refresh() { update(table.turn, table.scores, table.outcome) }
}

private enum TouchPhase { case began, moved, ended, cancelled }

private struct TouchSurface: UIViewRepresentable {
    let onTouch: (ObjectIdentifier, Vector, TouchPhase) -> Void

    func makeUIView(context: Context) -> Pad {
        let view = Pad()
        view.isMultipleTouchEnabled = true
        view.isAccessibilityElement = false
        view.onTouch = onTouch
        return view
    }

    func updateUIView(_ view: Pad, context: Context) { view.onTouch = onTouch }

    final class Pad: UIControl {
        var onTouch: ((ObjectIdentifier, Vector, TouchPhase) -> Void)?

        override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) { send(touches, .began) }
        override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) { send(touches, .moved) }
        override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) { send(touches, .ended) }
        override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) { send(touches, .cancelled) }

        private func send(_ touches: Set<UITouch>, _ phase: TouchPhase) {
            guard bounds.width > 0, bounds.height > 0 else { return }
            for touch in touches {
                let point = touch.location(in: self)
                onTouch?(ObjectIdentifier(touch), Vector(point.x * 320 / bounds.width, point.y * 480 / bounds.height), phase)
            }
        }
    }
}
