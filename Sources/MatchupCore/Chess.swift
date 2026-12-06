public enum ChessKind: Int, CaseIterable {
    case pawn, knight, bishop, rook, queen, king
}

public struct ChessPiece: Equatable {
    public let player: Player
    public let kind: ChessKind
    fileprivate var moved = false
}

public struct Chess {
    public private(set) var turn: Player = .one
    public private(set) var outcome: Outcome = .playing
    private var board: [Position: ChessPiece] = [:]
    private var enPassant: Position?
    private var quietPlies = 0
    private var visits: [String: Int] = [:]
    public static let promotions: [ChessKind] = [.queen, .rook, .bishop, .knight]

    public init() {
        let back: [ChessKind] = [.rook, .knight, .bishop, .queen, .king, .bishop, .knight, .rook]
        for column in 0..<8 {
            board[Position(0, column)] = ChessPiece(player: .two, kind: back[column])
            board[Position(1, column)] = ChessPiece(player: .two, kind: .pawn)
            board[Position(6, column)] = ChessPiece(player: .one, kind: .pawn)
            board[Position(7, column)] = ChessPiece(player: .one, kind: back[column])
        }
        visits[key()] = 1
    }

    public subscript(_ position: Position) -> ChessPiece? { board[position] }

    private static func onBoard(_ position: Position) -> Bool {
        (0..<8).contains(position.row) && (0..<8).contains(position.column)
    }

    private static func clearLine(_ source: Position, _ target: Position, _ board: [Position: ChessPiece]) -> Bool {
        let row = (target.row - source.row).signum()
        let column = (target.column - source.column).signum()
        var cursor = source.offset(row, column)
        while cursor != target {
            if board[cursor] != nil { return false }
            cursor = cursor.offset(row, column)
        }
        return true
    }

    private static func attacks(from source: Position, to target: Position, piece: ChessPiece,
                                on board: [Position: ChessPiece]) -> Bool {
        guard source != target else { return false }
        let row = target.row - source.row
        let column = target.column - source.column
        let vertical = abs(row)
        let horizontal = abs(column)
        switch piece.kind {
        case .pawn: return row == (piece.player == .one ? -1 : 1) && horizontal == 1
        case .knight: return vertical * horizontal == 2
        case .king: return max(vertical, horizontal) == 1
        case .bishop: return vertical == horizontal && clearLine(source, target, board)
        case .rook: return (row == 0 || column == 0) && clearLine(source, target, board)
        case .queen: return (row == 0 || column == 0 || vertical == horizontal) && clearLine(source, target, board)
        }
    }

    private static func threatened(_ target: Position, by player: Player, on board: [Position: ChessPiece]) -> Bool {
        board.contains { source, piece in
            piece.player == player && attacks(from: source, to: target, piece: piece, on: board)
        }
    }

    private static func checked(_ player: Player, on board: [Position: ChessPiece]) -> Bool {
        guard let king = board.first(where: { $0.value.player == player && $0.value.kind == .king })?.key else {
            return true
        }
        return threatened(king, by: player.opponent, on: board)
    }

    public var inCheck: Bool { Self.checked(turn, on: board) }

    private func pseudoLegal(from source: Position, to target: Position, piece: ChessPiece) -> Bool {
        guard Self.onBoard(target), source != target, board[target]?.player != piece.player,
              board[target]?.kind != .king else { return false }
        let row = target.row - source.row
        let column = target.column - source.column
        switch piece.kind {
        case .pawn:
            let direction = piece.player == .one ? -1 : 1
            if column == 0 && board[target] == nil {
                return row == direction ||
                    (row == 2 * direction && !piece.moved && board[source.offset(direction, 0)] == nil)
            }
            return row == direction && abs(column) == 1 && (board[target] != nil || enPassant == target)
        case .king where row == 0 && abs(column) == 2:
            let rook = Position(source.row, column > 0 ? 7 : 0)
            guard !piece.moved, board[rook]?.kind == .rook, board[rook]?.player == piece.player,
                  board[rook]?.moved == false, Self.clearLine(source, rook, board),
                  !Self.checked(piece.player, on: board) else { return false }
            let intermediate = source.offset(0, column.signum())
            var crossing = board
            crossing[source] = nil
            crossing[intermediate] = piece
            return !Self.checked(piece.player, on: crossing)
        default:
            return Self.attacks(from: source, to: target, piece: piece, on: board)
        }
    }

    private func movedBoard(from source: Position, to target: Position, piece: ChessPiece,
                            promotion: ChessKind) -> [Position: ChessPiece] {
        var next = board
        next[source] = nil
        let promotes = piece.kind == .pawn && (target.row == 0 || target.row == 7)
        next[target] = ChessPiece(player: piece.player, kind: promotes ? promotion : piece.kind, moved: true)
        if piece.kind == .pawn && source.column != target.column && target == enPassant && board[target] == nil {
            next[Position(source.row, target.column)] = nil
        }
        if piece.kind == .king && abs(target.column - source.column) == 2 {
            let direction = (target.column - source.column).signum()
            let rookSource = Position(source.row, direction == 1 ? 7 : 0)
            next[rookSource] = nil
            next[source.offset(0, direction)] = ChessPiece(player: piece.player, kind: .rook, moved: true)
        }
        return next
    }

    public func isLegal(from source: Position, to target: Position) -> Bool {
        guard outcome == .playing, let piece = board[source], piece.player == turn,
              pseudoLegal(from: source, to: target, piece: piece) else { return false }
        return !Self.checked(piece.player, on: movedBoard(from: source, to: target, piece: piece, promotion: .queen))
    }

    public func destinations(from source: Position) -> [Position] {
        (0..<8).flatMap { row in (0..<8).map { Position(row, $0) } }
            .filter { isLegal(from: source, to: $0) }
    }

    @discardableResult
    public mutating func play(from source: Position, to target: Position, promotion: ChessKind = .queen) -> Bool {
        guard Self.promotions.contains(promotion), isLegal(from: source, to: target),
              let piece = board[source] else { return false }
        quietPlies = piece.kind == .pawn || board[target] != nil ? 0 : quietPlies + 1
        board = movedBoard(from: source, to: target, piece: piece, promotion: promotion)
        enPassant = piece.kind == .pawn && abs(source.row - target.row) == 2
            ? Position((source.row + target.row) / 2, source.column) : nil
        turn = turn.opponent
        if !board.keys.contains(where: { !destinations(from: $0).isEmpty }) {
            outcome = inCheck ? .won(turn.opponent) : .draw
        } else if quietPlies >= 100 || insufficientMaterial {
            outcome = .draw
        } else {
            let current = key()
            visits[current, default: 0] += 1
            if visits[current, default: 0] >= 3 { outcome = .draw }
        }
        return true
    }

    private var insufficientMaterial: Bool {
        let material = board.filter { $0.value.kind != .king }
        if material.count <= 1 {
            return material.values.allSatisfy { $0.kind == .bishop || $0.kind == .knight }
        }
        guard let first = material.first, first.value.kind == .bishop else { return false }
        let squareColor = (first.key.row + first.key.column) % 2
        return material.allSatisfy { square, piece in
            piece.kind == .bishop && (square.row + square.column) % 2 == squareColor
        }
    }

    private func key() -> String {
        var result = "\(turn.rawValue):"
        for row in 0..<8 {
            for column in 0..<8 {
                if let piece = board[Position(row, column)] {
                    result += String(piece.kind.rawValue + 6 * piece.player.rawValue, radix: 16)
                } else { result += "_" }
            }
        }
        for row in [0, 7] {
            let king = board[Position(row, 4)]
            for column in [0, 7] {
                let rook = board[Position(row, column)]
                result += king?.kind == .king && king?.moved == false &&
                    rook?.kind == .rook && rook?.moved == false ? "1" : "0"
            }
        }
        if let enPassant {
            let direction = turn == .one ? -1 : 1
            if [-1, 1].contains(where: { offset in
                let source = enPassant.offset(-direction, offset)
                return board[source]?.kind == .pawn && isLegal(from: source, to: enPassant)
            }) {
                result += ":\(enPassant.column)"
            }
        }
        return result
    }
}
