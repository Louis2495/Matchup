import SwiftUI
import UIKit
import AudioToolbox
#if canImport(MatchupCore)
import MatchupCore
#endif

struct MatchView: View {
    let game: Game
    let names: [String]
    let haptics: Bool
    let sound: Bool
    let record: (MatchRecord) -> Void
    let exit: (Bool) -> Void

    @Environment(\.colorScheme) private var appearance
    @State private var grid = GridGame(.ticTacToe)
    @State private var checkers = Checkers()
    @State private var chess = Chess()
    @State private var dots = Dots()
    @State private var mancala = Mancala()
    @State private var quiz: Quiz?
    @State private var selected: Position?
    @State private var matchViewID = UUID()
    @State private var activityTurn: Player = .one
    @State private var activityScores = [0, 0]
    @State private var began = Date()
    @State private var result: MatchRecord?
    @State private var confirmation: Confirmation?

    private enum Confirmation: String, Identifiable {
        case exit = "Leave match?", reset = "Restart match?"
        var id: String { rawValue }
    }

    private var turn: Player {
        if game.category == .drawing || game.category == .reflex || game == .battleship || game == .backgammon || game.category == .word || game.category == .party || game.category == .arcade { return activityTurn }
        switch game {
        case .checkers: return checkers.turn
        case .chess: return chess.turn
        case .dots: return dots.turn
        case .mancala: return mancala.turn
        default: return quiz?.turn ?? grid.turn
        }
    }

    private var tracksPoints: Bool {
        [.checkers, .dots, .mancala, .reversi].contains(game) || quiz != nil || game.category == .drawing || game.category == .reflex || game == .battleship || game == .backgammon || game.category == .word || game.category == .party || game.category == .arcade
    }

    private func score(_ player: Player) -> Int {
        if game.category == .drawing || game.category == .reflex || game == .battleship || game == .backgammon || game.category == .word || game.category == .party || game.category == .arcade { return activityScores[player.rawValue] }
        switch game {
        case .checkers: return checkers.score(player)
        case .dots: return dots.score(player)
        case .mancala: return mancala.score(player)
        case .reversi: return grid.score(player)
        default: return quiz?.score(player) ?? 0
        }
    }

    private func reset() {
        switch game {
        case .connect: grid = GridGame(.connectFour)
        case .gomoku: grid = GridGame(.gomoku)
        case .reversi: grid = GridGame(.reversi)
        default: grid = GridGame(.ticTacToe)
        }
        checkers = Checkers()
        chess = Chess()
        dots = Dots()
        mancala = Mancala()
        quiz = game.category == .trivia || game.category == .brain ? Quiz(game.questions()) : nil
        matchViewID = UUID()
        activityScores = [0, 0]
        activityTurn = .one
        selected = nil
        result = nil
        began = Date()
    }

    private func updateMatch(_ player: Player, _ points: [Int], _ outcome: Outcome) {
        activityTurn = player
        activityScores = points
        if outcome == .playing { feedback() }
        finishIfNeeded(outcome)
    }

    private func feedback() {
        if haptics { UISelectionFeedbackGenerator().selectionChanged() }
        if sound { AudioServicesPlaySystemSound(1104) }
    }

    private func finishIfNeeded(_ outcome: Outcome) {
        guard outcome != .playing, result == nil else { return }
        let winner: Player?
        if case let .won(player) = outcome { winner = player } else { winner = nil }
        let scores = Player.allCases.map { tracksPoints ? score($0) : ($0 == winner ? 1 : 0) }
        let entry = MatchRecord(gameID: game.rawValue, winner: winner, names: names, scores: scores,
                                duration: max(0, Int(Date().timeIntervalSince(began))))
        result = entry
        if haptics { UINotificationFeedbackGenerator().notificationOccurred(.success) }
        record(entry)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 22) {
                    if let result {
                        results(result)
                    } else {
                        playerStrip
                        switch game {
                        case .dots: dotsBoard
                        case .mancala: mancalaBoard
                        case .checkers: checkersBoard
                        case .backgammon:
                            BackgammonBoard(update: updateMatch).id(matchViewID)
                        case .battleship:
                            FleetBoard(names: names, update: updateMatch).id(matchViewID)
                        case .hangman:
                            HangmanGame(names: names, update: updateMatch).id(matchViewID)
                        case .categories, .unscramble, .twenty, .longest, .twoTruths, .knowYou, .wouldRather, .rank, .debate:
                            ConversationGame(game: game, names: names, update: updateMatch).id(matchViewID)
                        case .airHockey, .pong, .miniGolf, .pool:
                            ArcadeBoard(game: game, update: updateMatch).id(matchViewID)
                        case .chess:
                            ChessBoard(chess: $chess) {
                                feedback()
                                finishIfNeeded(chess.outcome)
                            }
                            .id(matchViewID)
                        case .ticTacToe, .connect, .gomoku, .reversi: gridBoard
                        case .drawGuess, .oneLine, .copyDrawing, .completeDrawing, .pictionary:
                            DrawingGame(game: game, names: names, update: updateMatch).id(matchViewID)
                        case .reaction, .colorReflex, .stopTimer, .memoryFlash, .reflexDuel:
                            ReflexGame(game: game, names: names, update: updateMatch).id(matchViewID)
                        default:
                            if let quiz { quizView(quiz) }
                        }
                        DisclosureGroup("How to play") {
                            Text(game.instructions).frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.top, 8)
                        }
                        .padding(14)
                        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 17))
                    }
                }
                .padding(18)
                .frame(maxWidth: 610)
                .frame(maxWidth: .infinity)
            }
            .background((appearance == .dark ? night : cream).ignoresSafeArea())
            .navigationTitle(game.rawValue)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Exit") {
                        if result == nil { confirmation = .exit } else { exit(false) }
                    }
                }
                ToolbarItem(placement: .primaryAction) {
                    if result == nil {
                        Button { confirmation = .reset } label: {
                            Image(systemName: "arrow.counterclockwise").accessibilityLabel("Restart")
                        }
                    }
                }
            }
            .alert(item: $confirmation) { action in
                Alert(title: Text(action.rawValue), primaryButton: .destructive(Text(action == .exit ? "Leave" : "Restart")) {
                    if action == .exit { exit(false) } else { reset() }
                }, secondaryButton: .cancel())
            }
        }
        .onAppear(perform: reset)
    }

    private var playerStrip: some View {
        HStack(spacing: 10) {
            ForEach(Player.allCases, id: \.self) { player in
                HStack(spacing: 7) {
                    Text(player.mark).font(.title2.bold()).accessibilityHidden(true)
                    VStack(alignment: .leading) {
                        Text(names[player.rawValue]).font(.subheadline.bold()).lineLimit(1)
                        if turn == player && ![Game.reaction, .colorReflex, .airHockey, .pong].contains(game) { Text("Your turn").font(.caption2.bold()) }
                    }
                    Spacer(minLength: 0)
                    if tracksPoints { Text(score(player), format: .number).font(.headline.monospacedDigit()) }
                }
                .padding(11)
                .frame(minHeight: 59)
                .foregroundStyle(turn == player ? Color.white : Color.primary)
                .background(turn == player ? player.tint : player.tint.opacity(0.16), in: RoundedRectangle(cornerRadius: 16))
            }
        }
        .accessibilityElement(children: .combine)
    }

    private var gridBoard: some View {
        let gap: CGFloat = grid.rules == .gomoku ? 1 : 4
        return VStack(spacing: gap) {
            ForEach(0..<grid.rules.size.rows, id: \.self) { row in
                HStack(spacing: gap) {
                    ForEach(0..<grid.rules.size.columns, id: \.self) { column in
                        let position = Position(row, column)
                        let owner = grid[position]
                        Button {
                            if grid.play(position) { feedback(); finishIfNeeded(grid.outcome) }
                        } label: {
                            ZStack {
                                RoundedRectangle(cornerRadius: grid.rules == .gomoku ? 3 : 9)
                                    .fill(game.color.opacity(grid.lastMove == position ? 0.80 : 0.34))
                                if let owner {
                                    if game == .ticTacToe {
                                        Image(systemName: owner == .one ? "xmark" : "circle")
                                            .resizable().scaledToFit().padding(21).foregroundStyle(owner.tint)
                                    } else {
                                        Circle().fill(owner.tint).padding(game == .gomoku ? 1 : 5)
                                            .overlay {
                                                if owner == .two {
                                                    Circle().strokeBorder(.white.opacity(0.8), lineWidth: 1)
                                                        .padding(game == .gomoku ? 3 : 8)
                                                }
                                            }
                                    }
                                } else if game == .reversi && grid.isLegal(position) {
                                    Circle().fill(turn.tint).frame(width: 8, height: 8)
                                }
                            }
                            .aspectRatio(1, contentMode: .fit)
                        }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("grid-\(row)-\(column)")
                        .accessibilityLabel(owner.map { names[$0.rawValue] } ?? "Empty")
                        .accessibilityHint(game == .connect ? "Drop in column \(column + 1)" : "Row \(row + 1), column \(column + 1)")
                    }
                }
            }
        }
        .frame(maxWidth: game == .ticTacToe ? 365 : 540)
    }

    private var checkersBoard: some View {
        VStack(spacing: 2) {
            ForEach(0..<8, id: \.self) { row in
                HStack(spacing: 2) {
                    ForEach(0..<8, id: \.self) { column in
                        let position = Position(row, column)
                        let current = checkers.forcedPiece ?? selected
                        let highlighted = current == position || current.map { checkers.destinations(from: $0).contains(position) } == true
                        Button {
                            if let current, checkers.play(from: current, to: position) {
                                selected = checkers.forcedPiece
                                feedback()
                                finishIfNeeded(checkers.outcome)
                            } else if !checkers.destinations(from: position).isEmpty {
                                selected = position
                                feedback()
                            }
                        } label: {
                            ZStack {
                                Rectangle().fill(highlighted ? lemon : game.color.opacity((row + column) % 2 == 1 ? 0.55 : 0.16))
                                if let piece = checkers[position] {
                                    Circle().fill(piece.player.tint).padding(3)
                                    if piece.king {
                                        Image(systemName: "crown.fill").font(.caption2).foregroundStyle(.white)
                                    } else if piece.player == .two {
                                        Circle().strokeBorder(.white, lineWidth: 1).padding(7)
                                    }
                                }
                            }
                            .aspectRatio(1, contentMode: .fit)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(checkers[position].map { "\(names[$0.player.rawValue]) \($0.king ? "king" : "checker")" } ?? "Empty")
                        .accessibilityHint("Row \(row + 1), column \(column + 1)")
                    }
                }
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 13))
        .frame(maxWidth: 480)
    }

    private var mancalaBoard: some View {
        VStack(spacing: 12) {
            pitRow(Array((7..<13).reversed()))
            HStack {
                Label("\(mancala.score(.two))", systemImage: "tray.fill").foregroundStyle(coral)
                Spacer()
                Label("\(mancala.score(.one))", systemImage: "tray.fill").foregroundStyle(violet)
            }
            .font(.title3.bold())
            .padding(12)
            .background(.regularMaterial, in: Capsule())
            pitRow(Array(0..<6))
        }
    }

    private func pitRow(_ indexes: [Int]) -> some View {
        HStack(spacing: 4) {
            ForEach(indexes, id: \.self) { index in
                Button {
                    if mancala.play(index) { feedback(); finishIfNeeded(mancala.outcome) }
                } label: {
                    Text(mancala.pits[index], format: .number)
                        .font(.system(.headline, design: .rounded, weight: .heavy))
                        .frame(maxWidth: .infinity, minHeight: 48)
                        .foregroundStyle(ink)
                        .background(mancala.isLegal(index) ? game.color : game.color.opacity(0.37), in: Capsule())
                }
                .buttonStyle(.plain)
                .disabled(!mancala.isLegal(index))
                .accessibilityLabel("Pit \(index < 6 ? index + 1 : index - 6), \(mancala.pits[index]) seeds")
            }
        }
        .environment(\.colorScheme, .light)
    }

    private var dotsBoard: some View {
        VStack(spacing: 0) {
            ForEach(0...Dots.side, id: \.self) { row in
                HStack(spacing: 0) {
                    ForEach(0...Dots.side, id: \.self) { column in
                        Circle().fill(Color.primary).frame(width: 12, height: 12)
                            .accessibilityHidden(true)
                        if column < Dots.side { edgeButton(row, column, vertical: false) }
                    }
                }
                if row < Dots.side {
                    HStack(spacing: 0) {
                        ForEach(0...Dots.side, id: \.self) { column in
                            edgeButton(row, column, vertical: true)
                            if column < Dots.side {
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(dots.boxes[Position(row, column)]?.tint.opacity(0.35) ?? Color.clear)
                                    .frame(width: 54, height: 54).accessibilityHidden(true)
                            }
                        }
                    }
                }
            }
        }
        .padding(.vertical, 17)
    }

    private func edgeButton(_ row: Int, _ column: Int, vertical: Bool) -> some View {
        let edge = Edge(row: row, column: column, vertical: vertical)
        return Button {
            if dots.play(edge) { feedback(); finishIfNeeded(dots.outcome) }
        } label: {
            Capsule().fill(dots.edges[edge]?.tint ?? Color.secondary.opacity(0.26))
                .frame(width: vertical ? 5 : 48, height: vertical ? 48 : 5)
                .frame(width: vertical ? 12 : 54, height: vertical ? 54 : 12)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(dots.edges[edge] != nil)
        .accessibilityLabel("\(vertical ? "Vertical" : "Horizontal") line at row \(row + 1), column \(column + 1)")
    }

    private func quizView(_ state: Quiz) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Question \(state.index + 1) of \(state.questions.count)")
                .font(.subheadline.bold()).foregroundStyle(.secondary)
            ProgressView(value: Double(state.index + 1), total: Double(state.questions.count)).tint(violet)
            QuestionPrompt(value: state.question.prompt)
            ForEach(state.question.choices.indices, id: \.self) { index in
                let picked = state.selection == index
                let correct = state.selection != nil && state.question.answer == index
                Button {
                    if quiz?.answer(index) == true { feedback() }
                } label: {
                    HStack {
                        Text(state.question.choices[index]).font(.headline)
                        Spacer()
                        if correct || picked {
                            Image(systemName: correct ? "checkmark.circle.fill" : "xmark.circle.fill")
                                .accessibilityLabel(correct ? "Correct" : "Incorrect")
                        }
                    }
                    .padding(14)
                    .frame(minHeight: 50)
                    .foregroundStyle(correct || picked ? Color.white : Color.primary)
                    .background(correct ? AnyShapeStyle(violet) : picked ? AnyShapeStyle(coral) : AnyShapeStyle(Material.regular),
                                in: RoundedRectangle(cornerRadius: 15))
                }
                .buttonStyle(.plain)
                .disabled(state.selection != nil)
            }
            if state.selection != nil {
                Button(state.index + 1 == state.questions.count ? "See results" : "Pass to \(names[state.turn.opponent.rawValue])") {
                    quiz?.advance()
                    if let quiz { finishIfNeeded(quiz.outcome) }
                }
                .buttonStyle(.borderedProminent)
                .tint(violet)
                .controlSize(.large)
            }
        }
    }

    private func results(_ entry: MatchRecord) -> some View {
        VStack(spacing: 17) {
            Image(systemName: entry.winner == nil ? "hands.clap.fill" : "trophy.fill")
                .font(.system(size: 54, weight: .heavy))
                .foregroundStyle(ink)
                .frame(width: 120, height: 120)
                .background(lemon, in: RoundedRectangle(cornerRadius: 34))
                .accessibilityHidden(true)
            Text(entry.winner.map { "\(names[$0.rawValue]) wins!" } ?? "It’s a draw!")
                .font(.system(.largeTitle, design: .rounded, weight: .black))
                .multilineTextAlignment(.center)
            Text("\(entry.duration / 60)m \(entry.duration % 60)s played").foregroundStyle(.secondary)
            HStack {
                ForEach(Player.allCases, id: \.self) { player in
                    VStack {
                        Text(names[player.rawValue]).font(.headline)
                        Text(entry.scores[player.rawValue], format: .number).font(.largeTitle.bold())
                    }
                    .frame(maxWidth: .infinity)
                    .padding(15)
                    .foregroundStyle(.white)
                    .background(player.tint, in: RoundedRectangle(cornerRadius: 18))
                }
            }
            Button("Rematch", action: reset).buttonStyle(.borderedProminent).tint(violet)
            Button("Random game") { exit(true) }.buttonStyle(.bordered)
            Button("Return to library") { exit(false) }
        }
        .controlSize(.large)
        .padding(.vertical, 20)
    }
}
