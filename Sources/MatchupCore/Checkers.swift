public struct Checker: Equatable {
    public let player: Player
    public var king = false
}

public struct Checkers {
    public private(set) var turn: Player = .one
    public private(set) var outcome: Outcome = .playing
    public private(set) var forcedPiece: Position?
    private var pieces: [Position: Checker] = [:]
    private var quietPlies = 0
    private var visits: [String: Int] = [:]

    public init() {
        for row in 0..<8 where row < 3 || row > 4 {
            for column in 0..<8 where (row + column) % 2 == 1 {
                pieces[Position(row, column)] = Checker(player: row > 4 ? .one : .two)
            }
        }
        visits[key()] = 1
    }

    public subscript(_ position: Position) -> Checker? { pieces[position] }

    public func score(_ player: Player) -> Int { pieces.values.filter { $0.player == player }.count }

    private func available(from position: Position, captures: Bool) -> [Position] {
        guard let piece = pieces[position] else { return [] }
        let forward = piece.player == .one ? -1 : 1
        let rows = piece.king ? [forward, -forward] : [forward]
        let distance = captures ? 2 : 1
        return rows.flatMap { row in
            [-1, 1].compactMap { column -> Position? in
                let target = position.offset(row * distance, column * distance)
                guard (0..<8).contains(target.row), (0..<8).contains(target.column),
                      pieces[target] == nil else { return nil }
                if captures && pieces[position.offset(row, column)]?.player != piece.player.opponent {
                    return nil
                }
                return target
            }
        }
    }

    private var mustCapture: Bool {
        pieces.contains { position, piece in
            piece.player == turn && !available(from: position, captures: true).isEmpty
        }
    }

    public func destinations(from position: Position) -> [Position] {
        guard outcome == .playing, pieces[position]?.player == turn,
              forcedPiece == nil || forcedPiece == position else { return [] }
        return available(from: position, captures: forcedPiece != nil || mustCapture)
    }

    @discardableResult
    public mutating func play(from source: Position, to target: Position) -> Bool {
        guard destinations(from: source).contains(target),
              var piece = pieces.removeValue(forKey: source) else { return false }
        let capture = abs(target.row - source.row) == 2
        if capture {
            pieces.removeValue(forKey: Position((source.row + target.row) / 2, (source.column + target.column) / 2))
        }
        let promoted = !piece.king && target.row == (turn == .one ? 0 : 7)
        if promoted { piece.king = true }
        quietPlies = capture || !piece.king || promoted ? 0 : quietPlies + 1
        pieces[target] = piece
        if capture && !promoted && !available(from: target, captures: true).isEmpty {
            forcedPiece = target
            return true
        }
        forcedPiece = nil
        turn = turn.opponent
        if !pieces.keys.contains(where: { !destinations(from: $0).isEmpty }) {
            outcome = .won(turn.opponent)
        } else {
            let current = key()
            visits[current, default: 0] += 1
            if quietPlies >= 80 || visits[current, default: 0] >= 3 { outcome = .draw }
        }
        return true
    }

    private func key() -> String {
        var result = String(turn.rawValue)
        for row in 0..<8 {
            for column in 0..<8 {
                if let piece = pieces[Position(row, column)] {
                    result += String(1 + piece.player.rawValue * 2 + (piece.king ? 1 : 0))
                } else { result += "0" }
            }
        }
        return result
    }
}
