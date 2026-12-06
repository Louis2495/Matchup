import SwiftUI
#if canImport(MatchupCore)
import MatchupCore
#endif

struct FleetBoard: View {
    let names: [String]
    let update: (Player, [Int], Outcome) -> Void
    @State private var fleet = Fleet()
    @State private var covered = true
    @State private var vertical = false
    @State private var notice = ""

    var body: some View {
        VStack(spacing: 12) {
            if covered {
                Text("Pass to \(names[fleet.turn.rawValue])").font(.title2.bold())
                if !notice.isEmpty { Text(notice).font(.subheadline.bold()) }
                Button("I have the device") { covered = false; notice = "" }
                    .buttonStyle(.borderedProminent)
            } else {
                if let length = fleet.nextLength, fleet.settingUp {
                    Text("Place a ship of length \(length)").font(.headline)
                    Button(vertical ? "Vertical" : "Horizontal", systemImage: "arrow.clockwise") {
                        vertical.toggle()
                    }.buttonStyle(.bordered)
                } else {
                    Text("Choose a square to fire").font(.headline)
                }
                VStack(spacing: 2) {
                    ForEach(0..<Fleet.size, id: \.self) { row in
                        HStack(spacing: 2) {
                            ForEach(0..<Fleet.size, id: \.self) { column in
                                cell(Position(row, column))
                            }
                        }
                    }
                }
                .frame(maxWidth: 470)
                if !notice.isEmpty { Text(notice).font(.subheadline.bold()) }
            }
        }
        .tint(violet)
    }

    private func cell(_ square: Position) -> some View {
        let shot = fleet.shot(at: square, by: fleet.turn)
        let color: Color = switch shot {
        case .unknown: fleet.settingUp && fleet.ownShip(at: square) ? violet : Game.battleship.color.opacity(0.50)
        case .miss: .gray.opacity(0.35)
        case .hit: coral
        case .sunk: ink
        }
        let marker: String = switch shot {
        case .unknown: ""
        case .miss: "•"
        case .hit: "×"
        case .sunk: "■"
        }
        return Button {
            let previous = fleet.turn
            if fleet.settingUp {
                guard fleet.place(at: square, vertical: vertical) else {
                    notice = "That ship needs more room."
                    return
                }
                notice = ""
                if previous != fleet.turn { covered = true }
            } else {
                guard fleet.fire(at: square) else { return }
                if fleet.outcome == .playing {
                    let result = switch fleet.shot(at: square, by: previous) {
                    case .miss: "Miss"
                    case .hit: "Hit!"
                    case .sunk: "Ship sunk!"
                    case .unknown: ""
                    }
                    // The next player sees no part of the previous player’s board.
                    notice = "\(names[previous.rawValue]) fired: \(result)"
                    covered = true
                }
            }
            update(fleet.turn, Player.allCases.map(fleet.score), fleet.outcome)
        } label: {
            RoundedRectangle(cornerRadius: 4).fill(color)
                .overlay { Text(marker).font(.caption.bold()).foregroundStyle(shot == .miss ? Color.primary : Color.white) }
                .aspectRatio(1, contentMode: .fit)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Row \(square.row + 1), column \(square.column + 1), \(shot)")
    }
}

struct HangmanGame: View {
    let names: [String]
    let update: (Player, [Int], Outcome) -> Void
    @State private var setter: Player = .one
    @State private var word = ""
    @State private var guessed: Set<Character> = []
    @State private var misses = 0
    @State private var score = [0, 0]
    @State private var stage = 0

    private var guesser: Player { setter.opponent }
    private var alphabet: [Character] { Array("ABCDEFGHIJKLMNOPQRSTUVWXYZ") }
    private var normalized: String { String(word.uppercased().filter { alphabet.contains($0) }.prefix(16)) }
    private var complete: Bool { Set(word).isSubset(of: guessed) }
    private var done: Bool { complete || misses >= 6 }

    var body: some View {
        VStack(spacing: 12) {
            if stage == 0 {
                Text("Pass to \(names[setter.rawValue])").font(.title2.bold())
                SecureField("Enter a secret word", text: $word)
                    .textFieldStyle(.roundedBorder)
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.characters)
                    .submitLabel(.done)
                Button("Lock word") {
                    word = normalized
                    stage = 1
                    update(guesser, score, .playing)
                }.buttonStyle(.borderedProminent).disabled(normalized.count < 3)
            } else if stage == 1 {
                Text("Pass to \(names[guesser.rawValue])").font(.title2.bold())
                Button("Ready to guess") { stage = 2 }.buttonStyle(.borderedProminent)
            } else {
                Text(word.map { done || guessed.contains($0) ? String($0) : "_" }.joined(separator: " "))
                    .font(.system(.title2, design: .monospaced, weight: .black))
                    .minimumScaleFactor(0.45)
                    .lineLimit(1)
                ProgressView(value: Double(misses), total: 6).tint(coral)
                Text("\(6 - misses) misses left").font(.subheadline.bold())
                if done {
                    Text(complete ? "Word solved!" : "Out of guesses").font(.title2.bold())
                    Button(setter == .two ? "See results" : "Swap roles", action: advance)
                        .buttonStyle(.borderedProminent)
                } else {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 40))]) {
                        ForEach(alphabet, id: \.self) { letter in
                            Button(String(letter)) {
                                guessed.insert(letter)
                                if !word.contains(letter) { misses += 1 }
                                if complete {
                                    score[guesser.rawValue] += 1
                                    update(guesser, score, .playing)
                                }
                            }
                            .frame(minHeight: 44)
                            .disabled(guessed.contains(letter))
                            .buttonStyle(.bordered)
                        }
                    }
                }
            }
        }
        .tint(violet)
    }

    private func advance() {
        if setter == .one {
            setter = .two
            stage = 0
            word = ""
            guessed = []
            misses = 0
            update(setter, score, .playing)
        } else {
            let outcome: Outcome = score[0] == score[1] ? .draw : .won(score[0] > score[1] ? .one : .two)
            update(guesser, score, outcome)
        }
    }
}
