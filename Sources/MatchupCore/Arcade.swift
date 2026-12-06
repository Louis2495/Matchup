import Foundation
#if canImport(CoreGraphics)
import CoreGraphics
#endif

public struct Vector: Equatable {
    public var x: Double
    public var y: Double
    public init(_ x: Double, _ y: Double) { self.x = x; self.y = y }
    public static let zero = Vector(0, 0)
    public var length: Double { hypot(x, y) }
    public static func + (a: Self, b: Self) -> Self { Self(a.x + b.x, a.y + b.y) }
    public static func - (a: Self, b: Self) -> Self { Self(a.x - b.x, a.y - b.y) }
    public static func * (a: Self, b: Double) -> Self { Self(a.x * b, a.y * b) }
    public func dot(_ other: Self) -> Double { x * other.x + y * other.y }
    public func limited(to limit: Double) -> Self { length > limit ? self * (limit / length) : self }
}

public enum ArcadeMode { case pong, hockey, golf, pool }

public struct ArcadeBall: Identifiable {
    public let id: Int
    public var position: Vector
    public var velocity: Vector = .zero
}

public struct Arcade {
    public static let width = 320.0
    public static let height = 480.0
    public let mode: ArcadeMode
    public private(set) var balls: [ArcadeBall] = []
    public private(set) var handles = [Vector(160, 427), Vector(160, 53)]
    public private(set) var scores = [0, 0]
    public private(set) var turn: Player = .one
    public private(set) var outcome: Outcome = .playing
    public private(set) var serving = true
    public private(set) var aiming = true
    public private(set) var hole = 0
    public private(set) var groups: [Bool?] = [nil, nil]
    public private(set) var notice = ""
    private var puckTouch = [Vector.zero, Vector.zero]
    private var pocketed: [Int] = []
    private var firstContact: Int?
    private var clearedGroupAtShot = false
    private var scratched = false
    private var golfPosition = [Vector(160, 418), Vector(160, 418)]
    private var golfFinished = [false, false]
    private var holeStrokes = [0, 0]

    public init(_ mode: ArcadeMode) {
        self.mode = mode
        switch mode {
        case .pong, .hockey: center()
        case .golf: balls = [ArcadeBall(id: 0, position: golfPosition[0])]
        case .pool:
            balls = [ArcadeBall(id: 0, position: Vector(160, 375))]
            var index = 0
            let order = [1, 9, 2, 10, 8, 3, 4, 11, 5, 12, 13, 6, 14, 7, 15]
            for row in 0..<5 {
                for column in 0...row {
                    let position = Vector(160 + Double(column * 17) - Double(row) * 8.5, 175 - Double(row) * 15)
                    balls.append(ArcadeBall(id: order[index], position: position))
                    index += 1
                }
            }
        }
    }

    public var radius: Double {
        switch mode {
        case .pong, .golf: return 7
        case .hockey: return 10
        case .pool: return 8
        }
    }
    public var cup: Vector { [Vector(250, 68), Vector(77, 71), Vector(163, 65)][min(hole, 2)] }
    public var barriers: [CGRect] {
        switch hole {
        case 0: return [CGRect(x: 60, y: 220, width: 159, height: 18)]
        case 1: return [CGRect(x: 0, y: 191, width: 132, height: 18), CGRect(x: 188, y: 283, width: 132, height: 18)]
        default: return [CGRect(x: 80, y: 160, width: 170, height: 18), CGRect(x: 133, y: 260, width: 175, height: 18)]
        }
    }
    public static let pockets = [Vector(8, 8), Vector(312, 8), Vector(8, 240), Vector(312, 240), Vector(8, 472), Vector(312, 472)]

    private mutating func center() {
        handles = [Vector(160, 427), Vector(160, 53)]
        puckTouch = [Vector.zero, Vector.zero]
        balls = [ArcadeBall(id: 0, position: Vector(160, 240))]
        serving = true
    }

    public mutating func serve(verticalSign: Double, horizontal: Double) {
        guard serving, outcome == .playing, mode == .pong || mode == .hockey else { return }
        serving = false
        balls[0].velocity = Vector(horizontal, verticalSign * (mode == .pong ? 235 : 155))
    }

    public mutating func moveHandle(_ player: Player, to location: Vector) {
        guard outcome == .playing, mode == .pong || mode == .hockey else { return }
        let index = player.rawValue
        let margin = mode == .pong ? 39.0 : 22.0
        let x = min(320 - margin, max(margin, location.x))
        let y = player == .one ? min(458, max(265, location.y)) : max(22, min(215, location.y))
        let target = Vector(x, mode == .pong ? handles[index].y : y)
        puckTouch[index] = ((target - handles[index]) * 55).limited(to: 560)
        handles[index] = target
    }

    @discardableResult
    public mutating func shoot(pull: Vector) -> Bool {
        guard aiming, outcome == .playing, mode == .golf || mode == .pool,
              let cue = balls.firstIndex(where: { $0.id == 0 }), pull.length >= 8 else { return false }
        aiming = false
        balls[cue].velocity = (pull * -6).limited(to: mode == .pool ? 590 : 490)
        pocketed = []
        firstContact = nil
        scratched = false
        clearedGroupAtShot = groupCleared(turn)
        if mode == .golf {
            scores[turn.rawValue] += 1
            holeStrokes[turn.rawValue] += 1
        }
        return true
    }

    public mutating func step(_ dt: Double) {
        guard outcome == .playing, dt > 0, dt <= 0.02 else { return }
        switch mode {
        case .hockey, .pong:
            guard !serving else { return }
            tickDuel(dt)
        case .golf, .pool:
            guard !aiming else { return }
            tickTable(dt)
        }
    }

    private mutating func tickDuel(_ dt: Double) {
        var ball = balls[0]
        ball.position = ball.position + ball.velocity * dt
        if ball.position.x < radius || ball.position.x > 320 - radius {
            ball.position.x = min(320 - radius, max(radius, ball.position.x))
            ball.velocity.x *= -1
        }
        if mode == .pong {
            for player in Player.allCases {
                let paddle = handles[player.rawValue]
                let sign = player == .one ? 1.0 : -1.0
                let across = abs(ball.position.x - paddle.x) <= 38 + radius
                let plane = paddle.y - sign * (radius + 7)
                let crosses = (balls[0].position.y - plane) * sign <= 0 && (ball.position.y - plane) * sign >= 0
                if across && crosses && ball.velocity.y * sign > 0 {
                    ball.position.y = plane
                    ball.velocity.y = -sign * min(410, abs(ball.velocity.y) + 15)
                    ball.velocity.x = (ball.position.x - paddle.x) * 7
                }
            }
        } else {
            for player in Player.allCases {
                let index = player.rawValue
                let delta = ball.position - handles[index]
                let distance = delta.length
                if distance > 0 && distance < 30 {
                    let normal = delta * (1 / distance)
                    let approach = (ball.velocity - puckTouch[index]).dot(normal)
                    ball.position = handles[index] + normal * 30
                    if approach < 0 { ball.velocity = (ball.velocity - normal * (1.8 * approach)).limited(to: 625) }
                }
                puckTouch[index] = puckTouch[index] * 0.83
            }
            if (ball.position.x < 105 || ball.position.x > 215) &&
                (ball.position.y < radius || ball.position.y > 480 - radius) {
                ball.position.y = min(480 - radius, max(radius, ball.position.y))
                ball.velocity.y *= -1
            }
            ball.velocity = ball.velocity * pow(0.86, dt)
        }
        if ball.position.y < -radius || ball.position.y > 480 + radius {
            let scorer: Player = ball.position.y < 0 ? .one : .two
            scores[scorer.rawValue] += 1
            if scores[scorer.rawValue] >= 5 { outcome = .won(scorer) }
            else { center() }
        } else { balls[0] = ball }
    }

    private mutating func tickTable(_ dt: Double) {
        for index in balls.indices {
            var ball = balls[index]
            ball.position = ball.position + ball.velocity * dt
            ball.velocity = ball.velocity * pow(mode == .golf ? 0.32 : 0.41, dt)
            if ball.velocity.length < 7 { ball.velocity = .zero }
            if mode == .golf {
                let target = ball.position - cup
                if target.length < 12 && ball.velocity.length < 210 {
                    finishGolf(sunk: true)
                    return
                }
                for obstacle in barriers {
                    let padded = obstacle.insetBy(dx: -radius, dy: -radius)
                    if padded.contains(CGPoint(x: ball.position.x, y: ball.position.y)) {
                        let previous = balls[index].position
                        ball.position = previous
                        if previous.x <= padded.minX || previous.x >= padded.maxX { ball.velocity.x *= -0.72 }
                        else { ball.velocity.y *= -0.72 }
                    }
                }
            }
            if ball.position.x < radius || ball.position.x > 320 - radius {
                ball.position.x = min(320 - radius, max(radius, ball.position.x))
                ball.velocity.x *= -0.77
            }
            if ball.position.y < radius || ball.position.y > 480 - radius {
                ball.position.y = min(480 - radius, max(radius, ball.position.y))
                ball.velocity.y *= -0.77
            }
            balls[index] = ball
        }
        if mode == .pool {
            collide()
            while let index = balls.firstIndex(where: { ball in Self.pockets.contains { ($0 - ball.position).length < 17 } }) {
                let removed = balls.remove(at: index)
                if removed.id == 0 { scratched = true } else { pocketed.append(removed.id) }
            }
        }
        if balls.allSatisfy({ $0.velocity == .zero }) {
            if mode == .golf { finishGolf(sunk: false) } else { finishPool() }
        }
    }

    private mutating func collide() {
        for a in balls.indices {
            for b in balls.indices where b > a {
                let delta = balls[b].position - balls[a].position
                let length = delta.length
                guard length > 0.001 && length < radius * 2 else { continue }
                let normal = delta * (1 / length)
                let overlap = (2 * radius - length) / 2
                balls[a].position = balls[a].position - normal * overlap
                balls[b].position = balls[b].position + normal * overlap
                let impact = (balls[a].velocity - balls[b].velocity).dot(normal)
                if impact > 0 {
                    if firstContact == nil {
                        if balls[a].id == 0 { firstContact = balls[b].id }
                        if balls[b].id == 0 { firstContact = balls[a].id }
                    }
                    balls[a].velocity = balls[a].velocity - normal * (impact * 0.98)
                    balls[b].velocity = balls[b].velocity + normal * (impact * 0.98)
                }
            }
        }
    }

    private mutating func finishGolf(sunk: Bool) {
        let index = turn.rawValue
        golfPosition[index] = balls[0].position
        golfFinished[index] = sunk || holeStrokes[index] >= 12
        if golfFinished.allSatisfy({ $0 }) {
            hole += 1
            if hole == 3 {
                outcome = scores[0] == scores[1] ? .draw : .won(scores[0] < scores[1] ? .one : .two)
                return
            }
            golfPosition = [Vector(160, 418), Vector(160, 418)]
            golfFinished = [false, false]
            holeStrokes = [0, 0]
            turn = .one
        } else if !golfFinished[turn.opponent.rawValue] { turn = turn.opponent }
        balls = [ArcadeBall(id: 0, position: golfPosition[turn.rawValue])]
        aiming = true
    }

    private func groupCleared(_ player: Player) -> Bool {
        guard let stripes = groups[player.rawValue] else { return false }
        return !balls.contains { ball in ball.id != 0 && ball.id != 8 && (ball.id > 8) == stripes }
    }

    private mutating func finishPool() {
        let group = groups[turn.rawValue]
        let legalContact = firstContact.map { id in
            if clearedGroupAtShot { return id == 8 }
            if let group { return id != 8 && (id > 8) == group }
            return id != 8
        } ?? false
        let foul = scratched || !legalContact
        if pocketed.contains(8) {
            outcome = .won(clearedGroupAtShot && !foul ? turn : turn.opponent)
            return
        }
        if group == nil && !foul, let first = pocketed.first {
            groups[turn.rawValue] = first > 8
            groups[turn.opponent.rawValue] = first <= 8
        }
        for player in Player.allCases {
            if let stripes = groups[player.rawValue] {
                scores[player.rawValue] = 7 - balls.filter { $0.id != 0 && $0.id != 8 && ($0.id > 8) == stripes }.count
            }
        }
        let pocketedOwn = groups[turn.rawValue].map { stripes in pocketed.contains { ($0 > 8) == stripes } } ?? false
        if foul || !pocketedOwn { turn = turn.opponent }
        if scratched {
            let locations = stride(from: 160, through: 280, by: 20).map { Vector(Double($0), 375) } +
                stride(from: 140, through: 40, by: -20).map { Vector(Double($0), 375) }
            if let available = locations.first(where: { candidate in
                balls.allSatisfy { ($0.position - candidate).length >= 2 * radius }
            }) {
                balls.append(ArcadeBall(id: 0, position: available))
            } else {
                for y in stride(from: 390, to: 100, by: -20) {
                    let candidate = Vector(160, Double(y))
                    if balls.allSatisfy({ ($0.position - candidate).length >= 2 * radius }) {
                        balls.append(ArcadeBall(id: 0, position: candidate))
                        break
                    }
                }
            }
        }
        notice = foul ? "Foul · turn passes" : pocketedOwn ? "Shoot again" : "Turn passes"
        aiming = true
    }
}
