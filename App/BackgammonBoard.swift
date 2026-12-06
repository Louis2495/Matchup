import SwiftUI
#if canImport(MatchupCore)
import MatchupCore
#endif

struct BackgammonBoard: View {
    let update: (Player, [Int], Outcome) -> Void
    @State private var game = Backgammon()
    @State private var source: Int?
    @State private var selectedDie: Int?
    @State private var lastRoll = ""

    var body: some View {
        let legal = game.legalMoves
        VStack(spacing: 14) {
            if game.dice.isEmpty {
                Button(game.opened ? "Roll dice" : "Roll for first turn") {
                    let opening = !game.opened
                    let first = Int.random(in: 1...6)
                    let second = Int.random(in: 1...6)
                    if game.roll(first, second) {
                        lastRoll = opening ? "Opening roll: \(first) and \(second)" : ""
                        refresh()
                    } else { lastRoll = "Both rolled \(first). Roll again." }
                }.buttonStyle(.borderedProminent)
            } else {
                HStack {
                    ForEach(Array(Set(game.dice)).sorted(), id: \.self) { die in
                        Button("\(die)") {
                            selectedDie = selectedDie == die ? nil : die
                        }
                        .buttonStyle(.bordered)
                        .tint(selectedDie == die ? coral : violet)
                    }
                    Text(game.dice.map(String.init).joined(separator: " · ")).font(.subheadline.monospacedDigit())
                }
                if legal.isEmpty {
                    Button("No legal moves · Pass") { if game.pass() { refresh() } }
                        .buttonStyle(.borderedProminent)
                }
            }
            if !lastRoll.isEmpty { Text(lastRoll).font(.caption) }
            lane(Array(12..<24), legal: legal)
            HStack {
                Button("Bar \(game.bar[game.turn.rawValue])") { source = 24 }
                    .disabled(!legal.contains { $0.from == 24 })
                Spacer()
                Button("Bear off") { play(to: 25, legal: legal) }
                    .disabled(!destinations(legal).contains { $0.to == 25 })
            }.buttonStyle(.bordered)
            lane(Array((0..<12).reversed()), legal: legal)
        }
        .tint(violet)
    }

    private func destinations(_ legal: [Backgammon.Move]) -> [Backgammon.Move] {
        legal.filter { move in
            move.from == source && (selectedDie == nil || move.die == selectedDie)
        }
    }

    private func lane(_ points: [Int], legal: [Backgammon.Move]) -> some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(minimum: 16), spacing: 3), count: 6), spacing: 4) {
            ForEach(points, id: \.self) { point in
                let destination = destinations(legal).contains { $0.to == point }
                Button {
                    if destination { play(to: point, legal: legal) }
                    else if legal.contains(where: { $0.from == point }) { source = point; selectedDie = nil }
                } label: {
                    VStack(spacing: 5) {
                        Text("\(point + 1)").font(.caption2.monospacedDigit())
                        if let owner = game.owner(point) {
                            Text("\(game.count(point))")
                                .font(.caption.bold())
                                .foregroundStyle(.white)
                                .padding(5)
                                .background(owner.tint, in: Circle())
                        } else {
                            Image(systemName: "circle").font(.caption2).opacity(0.40)
                        }
                    }
                    .frame(maxWidth: .infinity, minHeight: 55)
                    .foregroundStyle(ink)
                    .background(source == point ? lemon : destination ? Game.backgammon.color : Game.backgammon.color.opacity(0.46),
                                in: RoundedRectangle(cornerRadius: 8))
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Point \(point + 1), \(game.count(point)) checkers")
            }
        }
    }

    private func play(to target: Int, legal: [Backgammon.Move]) {
        guard let move = destinations(legal).first(where: { $0.to == target }), game.play(move) else { return }
        refresh()
    }

    private func refresh() {
        source = nil
        selectedDie = nil
        update(game.turn, Player.allCases.map(game.score), game.outcome)
    }
}
