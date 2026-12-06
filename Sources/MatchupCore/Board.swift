public enum Player: Int, CaseIterable, Codable {
    case one, two
    public var opponent: Self { self == .one ? .two : .one }
}

public struct Position: Hashable {
    public let row: Int
    public let column: Int
    public init(_ row: Int, _ column: Int) {
        self.row = row
        self.column = column
    }
    func offset(_ rowDelta: Int, _ columnDelta: Int) -> Self {
        Self(row + rowDelta, column + columnDelta)
    }
}

public enum Outcome: Equatable {
    case playing, draw, won(Player)
}

public enum GridRules: Equatable {
    case ticTacToe, connectFour, gomoku, reversi

    public var size: (rows: Int, columns: Int) {
        switch self {
        case .ticTacToe: return (3, 3)
        case .connectFour: return (6, 7)
        case .gomoku: return (15, 15)
        case .reversi: return (8, 8)
        }
    }

    var winningLength: Int {
        switch self {
        case .ticTacToe: return 3
        case .connectFour: return 4
        case .gomoku: return 5
        case .reversi: return 0
        }
    }
}

public struct GridGame {
    public let rules: GridRules
    public private(set) var turn: Player = .one
    public private(set) var outcome: Outcome = .playing
    public private(set) var lastMove: Position?
    private var pieces: [Position: Player] = [:]

    private static let axes = [(0, 1), (1, 0), (1, 1), (1, -1)]
    private static let directions = axes + axes.map { (-$0.0, -$0.1) }

    public init(_ rules: GridRules) {
        self.rules = rules
        if rules == .reversi {
            pieces[Position(3, 4)] = .one
            pieces[Position(4, 3)] = .one
            pieces[Position(3, 3)] = .two
            pieces[Position(4, 4)] = .two
        }
    }

    public subscript(_ position: Position) -> Player? { pieces[position] }

    public func score(_ player: Player) -> Int { pieces.values.filter { $0 == player }.count }

    private func contains(_ position: Position) -> Bool {
        (0..<rules.size.rows).contains(position.row) &&
        (0..<rules.size.columns).contains(position.column)
    }

    private func landing(_ column: Int) -> Position? {
        guard (0..<rules.size.columns).contains(column) else { return nil }
        return (0..<rules.size.rows).reversed().map { Position($0, column) }
            .first { pieces[$0] == nil }
    }

    private func flips(at position: Position, for player: Player) -> [Position] {
        guard contains(position), pieces[position] == nil else { return [] }
        return Self.directions.flatMap { rowDelta, columnDelta -> [Position] in
            var cursor = position.offset(rowDelta, columnDelta)
            var candidates: [Position] = []
            while pieces[cursor] == player.opponent {
                candidates.append(cursor)
                cursor = cursor.offset(rowDelta, columnDelta)
            }
            return pieces[cursor] == player ? candidates : []
        }
    }

    private func hasReversiMove(_ player: Player) -> Bool {
        for row in 0..<rules.size.rows {
            for column in 0..<rules.size.columns {
                if !flips(at: Position(row, column), for: player).isEmpty { return true }
            }
        }
        return false
    }

    public func isLegal(_ position: Position) -> Bool {
        guard outcome == .playing, contains(position) else { return false }
        switch rules {
        case .connectFour: return landing(position.column) != nil
        case .reversi: return !flips(at: position, for: turn).isEmpty
        default: return pieces[position] == nil
        }
    }

    @discardableResult
    public mutating func play(_ target: Position) -> Bool {
        guard isLegal(target) else { return false }
        let position = rules == .connectFour ? landing(target.column) ?? target : target
        if rules == .reversi {
            for flipped in flips(at: position, for: turn) { pieces[flipped] = turn }
        }
        pieces[position] = turn
        lastMove = position
        if rules == .reversi {
            if hasReversiMove(turn.opponent) { turn = turn.opponent }
            else if !hasReversiMove(turn) {
                let first = score(.one)
                let second = score(.two)
                outcome = first == second ? .draw : .won(first > second ? .one : .two)
            }
        } else if Self.axes.contains(where: { rowDelta, columnDelta in
            let forward = run(from: position, rowDelta, columnDelta)
            let backward = run(from: position, -rowDelta, -columnDelta)
            return forward + backward + 1 >= rules.winningLength
        }) {
            outcome = .won(turn)
        } else if pieces.count == rules.size.rows * rules.size.columns {
            outcome = .draw
        } else {
            turn = turn.opponent
        }
        return true
    }

    private func run(from position: Position, _ rowDelta: Int, _ columnDelta: Int) -> Int {
        var count = 0
        var cursor = position.offset(rowDelta, columnDelta)
        while pieces[cursor] == turn {
            count += 1
            cursor = cursor.offset(rowDelta, columnDelta)
        }
        return count
    }
}
