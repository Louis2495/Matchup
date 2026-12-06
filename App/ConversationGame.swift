import SwiftUI
import Combine
#if canImport(MatchupCore)
import MatchupCore
#endif

struct ConversationGame: View {
    let game: Game
    let names: [String]
    let update: (Player, [Int], Outcome) -> Void

    private enum Stage { case ready, input, handoff, second, review, race, speaking }
    private let ticks = Timer.publish(every: 0.2, on: .main, in: .common).autoconnect()
    @State private var stage: Stage = .ready
    @State private var player: Player = .one
    @State private var scores = [0, 0]
    @State private var round = 0
    @State private var text = ""
    @State private var prior = ""
    @State private var message = ""
    @State private var words: [String] = []
    @State private var truthFields = ["", "", ""]
    @State private var answers: [Int] = []
    @State private var ranks: [Int] = []
    @State private var previousRanks: [Int] = []
    @State private var order = [0, 1, 2]
    @State private var questions: [String] = []
    @State private var deadline: ContinuousClock.Instant?
    @State private var seconds = 0
    @State private var offset = Int.random(in: 0..<16)
    @State private var validity = [true, true]

    private static let dilemmas = [
        ["Always arrive ten minutes early", "Always arrive ten minutes late"],
        ["Explore the deep sea", "Explore outer space"],
        ["Speak every language", "Play every instrument"],
        ["Only travel by train", "Only travel by boat"],
        ["Have a library at home", "Have a movie theater at home"],
        ["Live above a bakery", "Live above a bookstore"]
    ]
    private static let preferences = [
        ["A lazy morning", "A sunrise hike", "Breakfast out", "An early movie"],
        ["Beach", "Mountains", "City", "Countryside"],
        ["Sweet", "Salty", "Sour", "Spicy"],
        ["Comedy", "Mystery", "Adventure", "Documentary"],
        ["A picnic", "A concert", "An art museum", "A game night"],
        ["Cooking", "Gardening", "Playing music", "Painting"]
    ]
    private static let topics = [
        "Breakfast foods should be served all day.",
        "Every house should have a bookcase with a secret door.",
        "Rainy days are better than sunny days.",
        "Road trips should always follow the scenic route.",
        "Dessert should come first.",
        "Everyone should try a year without alarm clocks."
    ]
    private static let categories = ["Fruit", "Things you pack for a trip", "Musical instruments", "Sports", "Sea animals", "Things with wheels", "Kitchen tools", "Flowers"]
    private static let puzzles = [("PLANET", "TNLPEA"), ("PICNIC", "CINICP"), ("KETTLE", "ETKELT"), ("BALLOON", "LOBANOL"),
                                  ("TUNNEL", "LUTNEN"), ("ROCKET", "CKTROE"), ("MARKET", "AKTRME"), ("GARDEN", "EDNRAG")]
    private static let racks = ["AEILNRST", "ACDEILPT", "AEGINRST", "ACEHINRT", "ACEILNPS", "AEGILOST"]

    private var currentCategory: String { Self.categories[(round + offset) % Self.categories.count] }
    private var puzzle: (String, String) { Self.puzzles[(round + offset) % Self.puzzles.count] }
    private var rack: String { Self.racks[(round + offset) % Self.racks.count] }
    private var choices: [String] {
        if game == .wouldRather { return Self.dilemmas[(round + offset) % Self.dilemmas.count] }
        return Self.preferences[(round + offset) % Self.preferences.count]
    }
    private var clean: String { text.trimmingCharacters(in: .whitespacesAndNewlines) }
    private var limit: Int {
        switch game {
        case .twenty, .twoTruths: return 2
        case .knowYou: return 6
        case .wouldRather: return 5
        default: return 3
        }
    }
    private var finished: Bool {
        if game == .categories || game == .unscramble { return scores.contains(3) }
        return round + 1 == limit
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            switch stage {
            case .ready, .handoff:
                Text(stage == .ready && game == .unscramble ? "Get ready to race" : "Pass to \(names[player.rawValue])")
                    .font(.title2.bold())
                Button("I’m ready") {
                    if stage == .handoff {
                        stage = .second
                    } else if game == .unscramble {
                        stage = .race
                    } else if game == .debate {
                        stage = .speaking
                        startTimer(30)
                    } else {
                        stage = .input
                        if game == .categories { startTimer(15) }
                    }
                }.buttonStyle(.borderedProminent)
            case .input: input
            case .second: second
            case .race:
                Text(puzzle.1).font(.system(.largeTitle, design: .monospaced, weight: .black))
                HStack {
                    ForEach(Player.allCases, id: \.self) { contender in
                        Button(names[contender.rawValue]) { setPlayer(contender); stage = .input }.tint(contender.tint)
                    }
                }.buttonStyle(.borderedProminent)
            case .speaking:
                Text(Self.topics[(round + offset) % Self.topics.count]).font(.title2.bold())
                Text(player == .one ? "Argue for" : "Argue against").font(.headline)
                Text("\(seconds) seconds").font(.system(.title, design: .monospaced, weight: .bold))
                Button("Finish speaking", action: speakingFinished).buttonStyle(.borderedProminent)
            case .review: review
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 22))
        .controlSize(.large)
        .tint(violet)
        .onReceive(ticks) { _ in
            guard let deadline else { return }
            let remaining = ContinuousClock.now.duration(to: deadline)
            seconds = max(0, Int(remaining.components.seconds) + 1)
            if remaining <= .zero {
                if game == .categories { award(player.opponent, message: "Time’s up!") }
                else { speakingFinished() }
            }
        }
    }

    @ViewBuilder private var input: some View {
        switch game {
        case .categories:
            Text(currentCategory).font(.title2.bold())
            Text("\(seconds) seconds").font(.headline.monospacedDigit())
            field("Name something")
            Button("Submit") {
                if words.contains(where: { equals($0, clean) }) {
                    award(player.opponent, message: "That answer was already used.")
                } else {
                    words.append(clean)
                    text = ""
                    setPlayer(player.opponent)
                    startTimer(15)
                }
            }.buttonStyle(.borderedProminent).disabled(clean.isEmpty)
            if let last = words.last {
                Button("Challenge “\(last)”") { award(player, message: "Previous answer challenged.") }
                Text(words.joined(separator: " · ")).font(.footnote)
            }
        case .unscramble:
            Text(puzzle.1).font(.system(.largeTitle, design: .monospaced, weight: .black))
            field("Your guess")
            Button("Check") {
                let correct = equals(clean, puzzle.0)
                award(correct ? player : player.opponent, message: "The word was \(puzzle.0).")
            }.buttonStyle(.borderedProminent).disabled(clean.isEmpty)
        case .twenty:
            SecureField("Secret word", text: $text).textFieldStyle(.roundedBorder).autocorrectionDisabled()
            Button("Lock word") { prior = clean; pass() }.buttonStyle(.borderedProminent).disabled(clean.isEmpty)
        case .longest:
            longestInput(first: true)
        case .twoTruths:
            Text("Two truths and one lie").font(.title2.bold())
            TextField("First truth", text: $truthFields[0]).textFieldStyle(.roundedBorder)
            TextField("Second truth", text: $truthFields[1]).textFieldStyle(.roundedBorder)
            TextField("Lie", text: $truthFields[2]).textFieldStyle(.roundedBorder)
            Button("Lock statements") {
                order.shuffle()
                pass()
            }
            .buttonStyle(.borderedProminent)
            .disabled(Set(truthFields.map { $0.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() }).count != 3 ||
                      truthFields.contains { $0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty })
        case .rank:
            rankingInput(first: true)
        default:
            options(game == .knowYou ? "Which do you like most?" : "Which would you rather?") { index in
                answers = [index]
                pass()
            }
        }
    }

    @ViewBuilder private var second: some View {
        switch game {
        case .twenty:
            Text("Ask aloud, then mark the answer").font(.headline)
            Text("\(questions.count) of 20 questions")
            HStack {
                ForEach(["Yes", "No", "Maybe"], id: \.self) { answer in
                    Button(answer) { questions.append(answer) }.buttonStyle(.bordered)
                }
            }.disabled(questions.count == 20)
            Text(questions.joined(separator: " · ")).font(.caption)
            field("Final guess")
            Button("Check guess") {
                let correct = equals(clean, prior)
                award(correct ? player : nil, message: "The word was \(prior).")
            }.buttonStyle(.borderedProminent).disabled(clean.isEmpty)
        case .longest:
            longestInput(first: false)
        case .twoTruths:
            Text("Which statement is the lie?").font(.title2.bold())
            ForEach(order, id: \.self) { index in
                Button(truthFields[index]) {
                    award(index == 2 ? player : nil, message: "The lie was “\(truthFields[2])”.")
                }.buttonStyle(.bordered)
            }
        case .rank:
            rankingInput(first: false)
        default:
            options(game == .knowYou ? "What did your partner choose?" : "Which would you rather?") { index in
                let matched = answers.first == index
                answers.append(index)
                if game == .wouldRather && matched { scores = scores.map { $0 + 1 } }
                award(game == .knowYou && matched ? player : nil, message: matched ? "You matched!" : "Different choices")
            }
        }
    }

    private func options(_ title: String, choose: @escaping (Int) -> Void) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title).font(.title2.bold())
            ForEach(choices.indices, id: \.self) { index in
                Button(choices[index]) { choose(index) }.buttonStyle(.bordered)
            }
        }
    }

    private func rankingInput(first: Bool) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Tap from favorite to least favorite").font(.headline)
            ForEach(choices.indices, id: \.self) { index in
                Button(ranks.firstIndex(of: index).map { "\($0 + 1). \(choices[index])" } ?? choices[index]) {
                    if let existing = ranks.firstIndex(of: index) { ranks.remove(at: existing) }
                    else { ranks.append(index) }
                }.buttonStyle(.bordered)
            }
            Button("Lock ranking") {
                if first {
                    previousRanks = ranks
                    ranks = []
                    pass()
                } else {
                    let matches = zip(previousRanks, ranks).filter { $0 == $1 }.count
                    scores = scores.map { $0 + matches }
                    award(nil, message: "\(matches) matching positions")
                }
            }.buttonStyle(.borderedProminent).disabled(ranks.count != choices.count)
        }
    }

    private func longestInput(first: Bool) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(rack).font(.system(.title, design: .monospaced, weight: .black))
            field("Build a word")
            Button("Lock word") {
                if first { words = [clean.uppercased()]; pass() }
                else { words.append(clean.uppercased()); stage = .review }
            }.buttonStyle(.borderedProminent).disabled(!fitsRack)
        }
    }

    @ViewBuilder private var review: some View {
        if game == .debate && message.isEmpty {
            Text("Which argument was more persuasive?").font(.headline)
            ForEach(Player.allCases, id: \.self) { contender in
                Button(names[contender.rawValue]) { award(contender, message: "\(names[contender.rawValue]) wins the round.") }
            }
            Button("Draw") { award(nil, message: "Round drawn.") }
        } else if game == .longest && message.isEmpty {
            Text("Mark each valid word").font(.headline)
            ForEach(words.indices, id: \.self) { index in
                Toggle("\(names[index]): \(words[index])", isOn: $validity[index])
            }
            Button("Score round") {
                let lengths = words.indices.map { validity[$0] ? words[$0].count : 0 }
                award(lengths[0] == lengths[1] ? nil : lengths[0] > lengths[1] ? .one : .two,
                      message: "\(lengths[0]) to \(lengths[1]) letters")
            }.buttonStyle(.borderedProminent)
        } else {
            Text(message).font(.title2.bold())
            if game == .rank {
                ForEach([previousRanks, ranks].indices, id: \.self) { index in
                    let ranking = index == 0 ? previousRanks : ranks
                    Text("\(names[index]): \(ranking.map { choices[$0] }.joined(separator: " › "))")
                }
            } else if answers.count == 2 {
                Text(answers.map { choices[$0] }.joined(separator: " · "))
            }
            Button(finished ? "See results" : "Next round", action: advance).buttonStyle(.borderedProminent)
        }
    }

    private func field(_ placeholder: String) -> some View {
        TextField(placeholder, text: $text)
            .textFieldStyle(.roundedBorder)
            .autocorrectionDisabled()
    }

    private var fitsRack: Bool {
        var available = Array(rack)
        guard clean.count >= 2 else { return false }
        for letter in clean.uppercased() {
            guard let index = available.firstIndex(of: letter) else { return false }
            available.remove(at: index)
        }
        return true
    }

    private func equals(_ first: String, _ second: String) -> Bool {
        first.compare(second, options: [.caseInsensitive, .diacriticInsensitive]) == .orderedSame
    }

    private func setPlayer(_ next: Player) {
        player = next
        update(player, scores, .playing)
    }

    private func pass() {
        text = ""
        setPlayer(player.opponent)
        stage = .handoff
    }

    private func startTimer(_ duration: Int) {
        seconds = duration
        deadline = ContinuousClock.now.advanced(by: .seconds(duration))
    }

    private func speakingFinished() {
        deadline = nil
        if player == .one { setPlayer(.two); stage = .ready }
        else { stage = .review }
    }

    private func award(_ winner: Player?, message: String) {
        deadline = nil
        if let winner { scores[winner.rawValue] += 1 }
        self.message = message
        stage = .review
        update(player, scores, .playing)
    }

    private func advance() {
        if finished {
            let outcome: Outcome = scores[0] == scores[1] ? .draw : .won(scores[0] > scores[1] ? .one : .two)
            update(player, scores, outcome)
            return
        }
        round += 1
        stage = .ready
        setPlayer([Game.twenty, .twoTruths, .knowYou, .categories, .unscramble].contains(game) && !round.isMultiple(of: 2) ? .two : .one)
        text = ""
        prior = ""
        answers = []
        ranks = []
        previousRanks = []
        message = ""
        words = []
        questions = []
        truthFields = ["", "", ""]
        validity = [true, true]
    }
}
