public struct Edge: Hashable {
    public let start: Position
    public let vertical: Bool

    public init(row: Int, column: Int, vertical: Bool) {
        self.start = Position(row, column)
        self.vertical = vertical
    }
}

public struct Dots {
    public private(set) var turn: Player = .one
    public private(set) var outcome: Outcome = .playing
    public private(set) var edges: [Edge: Player] = [:]
    public private(set) var boxes: [Position: Player] = [:]
    public static let side = 3

    public init() {}

    public func score(_ player: Player) -> Int { boxes.values.filter { $0 == player }.count }

    @discardableResult
    public mutating func play(_ edge: Edge) -> Bool {
        let row = edge.start.row
        let column = edge.start.column
        let side = Self.side
        let rows = 0..<(edge.vertical ? side : side + 1)
        let columns = 0..<(edge.vertical ? side + 1 : side)
        guard outcome == .playing, rows.contains(row), columns.contains(column),
              edges[edge] == nil else { return false }

        edges[edge] = turn
        let previousCount = boxes.count
        for row in 0..<side {
            for column in 0..<side {
                let box = Position(row, column)
                let sides = [
                    Edge(row: row, column: column, vertical: false),
                    Edge(row: row + 1, column: column, vertical: false),
                    Edge(row: row, column: column, vertical: true),
                    Edge(row: row, column: column + 1, vertical: true)
                ]
                if boxes[box] == nil, sides.allSatisfy({ edges[$0] != nil }) { boxes[box] = turn }
            }
        }
        if boxes.count == side * side {
            let first = score(.one)
            let second = score(.two)
            outcome = first == second ? .draw : .won(first > second ? .one : .two)
        } else if boxes.count == previousCount {
            turn = turn.opponent
        }
        return true
    }
}
