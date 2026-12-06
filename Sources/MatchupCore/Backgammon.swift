public struct Backgammon {
    public struct Move: Hashable {
        public let from: Int
        public let to: Int
        public let die: Int
    }

    public private(set) var points = Array(repeating: 0, count: 24)
    public private(set) var bar = [0, 0]
    public private(set) var borneOff = [0, 0]
    public private(set) var dice: [Int] = []
    public private(set) var turn: Player = .one
    public private(set) var outcome: Outcome = .playing
    public private(set) var opened = false

    public init() {
        points[23] = 2
        points[12] = 5
        points[7] = 3
        points[5] = 5
        for point in [5, 7, 12, 23] { points[23 - point] = -points[point] }
    }

    private func sign(_ player: Player) -> Int { player == .one ? 1 : -1 }
    private var direction: Int { -sign(turn) }

    public func count(_ point: Int) -> Int { abs(points[point]) }
    public func owner(_ point: Int) -> Player? {
        points[point] == 0 ? nil : points[point] > 0 ? .one : .two
    }
    public func score(_ player: Player) -> Int { borneOff[player.rawValue] }

    @discardableResult
    public mutating func roll(_ first: Int, _ second: Int) -> Bool {
        guard outcome == .playing, dice.isEmpty, (1...6).contains(first), (1...6).contains(second) else { return false }
        if !opened {
            guard first != second else { return false }
            turn = first > second ? .one : .two
            opened = true
        }
        dice = first == second ? Array(repeating: first, count: 4) : [first, second]
        return true
    }

    public var legalMoves: [Move] {
        let ranked = rawMoves().map { move -> (Move, Int) in
            var next = self
            next.apply(move)
            return (move, 1 + next.maximumPlays())
        }
        guard let maximum = ranked.map(\.1).max() else { return [] }
        let best = ranked.filter { $0.1 == maximum }.map(\.0)
        if maximum == 1, dice.count == 2, dice[0] != dice[1], let larger = best.map(\.die).max() {
            return best.filter { $0.die == larger }
        }
        return best
    }

    private func maximumPlays() -> Int {
        rawMoves().map { move in
            var next = self
            next.apply(move)
            return 1 + next.maximumPlays()
        }.max() ?? 0
    }

    private func rawMoves() -> [Move] {
        guard outcome == .playing else { return [] }
        let onBar = bar[turn.rawValue] > 0
        let ownPoints = points.indices.filter { owner($0) == turn }
        let sources = onBar ? [24] : ownPoints
        let home = turn == .one ? 0..<6 : 18..<24
        let canBear = !onBar && ownPoints.allSatisfy { home.contains($0) }
        return Set(dice).sorted().flatMap { die in
            sources.compactMap { source -> Move? in
                let entry = turn == .one ? 24 : -1
                let target = (onBar ? entry : source) + die * direction
                if points.indices.contains(target) {
                    guard points[target] * sign(turn) >= -1 else { return nil }
                    return Move(from: source, to: target, die: die)
                }
                guard canBear else { return nil }
                let needed = turn == .one ? source + 1 : 24 - source
                let farther = ownPoints.contains { turn == .one ? $0 > source : $0 < source }
                guard die == needed || (die > needed && !farther) else { return nil }
                return Move(from: source, to: 25, die: die)
            }
        }
    }

    private mutating func apply(_ move: Move) {
        let side = sign(turn)
        let index = turn.rawValue
        if move.from == 24 { bar[index] -= 1 } else { points[move.from] -= side }
        if move.to == 25 {
            borneOff[index] += 1
            if borneOff[index] == 15 { outcome = .won(turn) }
        } else {
            if points[move.to] == -side {
                points[move.to] = 0
                bar[turn.opponent.rawValue] += 1
            }
            points[move.to] += side
        }
        if let die = dice.firstIndex(of: move.die) { dice.remove(at: die) }
    }

    @discardableResult
    public mutating func play(_ move: Move) -> Bool {
        guard legalMoves.contains(move) else { return false }
        apply(move)
        if dice.isEmpty && outcome == .playing { turn = turn.opponent }
        return true
    }

    @discardableResult
    public mutating func pass() -> Bool {
        guard outcome == .playing, !dice.isEmpty, legalMoves.isEmpty else { return false }
        dice = []
        turn = turn.opponent
        return true
    }
}
