public struct Mancala {
    public private(set) var pits = Array(repeating: 4, count: 14)
    public private(set) var turn: Player = .one
    public private(set) var outcome: Outcome = .playing

    public init() {
        pits[6] = 0
        pits[13] = 0
    }

    private func side(_ player: Player) -> Range<Int> { player == .one ? 0..<6 : 7..<13 }
    private func store(_ player: Player) -> Int { player == .one ? 6 : 13 }

    public func score(_ player: Player) -> Int { pits[store(player)] }

    public func isLegal(_ pit: Int) -> Bool {
        outcome == .playing && side(turn).contains(pit) && pits[pit] > 0
    }

    @discardableResult
    public mutating func play(_ pit: Int) -> Bool {
        guard isLegal(pit) else { return false }
        let seeds = pits[pit]
        pits[pit] = 0
        var destination = pit
        for _ in 0..<seeds {
            destination = (destination + 1) % 14
            if destination == store(turn.opponent) { destination = (destination + 1) % 14 }
            pits[destination] += 1
        }
        let opposite = 12 - destination
        if side(turn).contains(destination), pits[destination] == 1, pits[opposite] > 0 {
            pits[store(turn)] += 1 + pits[opposite]
            pits[destination] = 0
            pits[opposite] = 0
        }
        if Player.allCases.contains(where: { player in side(player).allSatisfy { pits[$0] == 0 } }) {
            for player in Player.allCases {
                for index in side(player) {
                    pits[store(player)] += pits[index]
                    pits[index] = 0
                }
            }
            let first = score(.one)
            let second = score(.two)
            outcome = first == second ? .draw : .won(first > second ? .one : .two)
        } else if destination != store(turn) {
            turn = turn.opponent
        }
        return true
    }
}
