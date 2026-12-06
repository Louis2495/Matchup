public struct Fleet {
    public static let size = 10
    public static let lengths = [5, 4, 3, 3, 2]
    public private(set) var turn: Player = .one
    public private(set) var outcome: Outcome = .playing
    public private(set) var settingUp = true
    private var ships = [[Set<Position>](), [Set<Position>]()]
    private var shots = [Set<Position>(), Set<Position>()]

    public init() {}

    public var nextLength: Int? {
        let index = ships[turn.rawValue].count
        return Self.lengths.indices.contains(index) ? Self.lengths[index] : nil
    }

    public func ownShip(at square: Position) -> Bool {
        ships[turn.rawValue].contains { $0.contains(square) }
    }

    public enum Shot { case unknown, miss, hit, sunk }

    public func shot(at square: Position, by player: Player) -> Shot {
        let fired = shots[player.rawValue]
        guard fired.contains(square) else { return .unknown }
        guard let vessel = ships[player.opponent.rawValue].first(where: { $0.contains(square) }) else {
            return .miss
        }
        return vessel.isSubset(of: fired) ? .sunk : .hit
    }

    public func score(_ player: Player) -> Int {
        ships[player.opponent.rawValue].filter { $0.isSubset(of: shots[player.rawValue]) }.count
    }

    private func inside(_ square: Position) -> Bool {
        (0..<Self.size).contains(square.row) && (0..<Self.size).contains(square.column)
    }

    @discardableResult
    public mutating func place(at square: Position, vertical: Bool) -> Bool {
        guard settingUp, let length = nextLength else { return false }
        let spaces = (0..<length).map { square.offset(vertical ? $0 : 0, vertical ? 0 : $0) }
        guard spaces.allSatisfy({ inside($0) && !ownShip(at: $0) }) else { return false }
        ships[turn.rawValue].append(Set(spaces))
        if nextLength == nil {
            if turn == .two { settingUp = false }
            turn = turn.opponent
        }
        return true
    }

    @discardableResult
    public mutating func fire(at square: Position) -> Bool {
        guard !settingUp, outcome == .playing, inside(square),
              shots[turn.rawValue].insert(square).inserted else { return false }
        if score(turn) == Self.lengths.count { outcome = .won(turn) }
        else { turn = turn.opponent }
        return true
    }
}
