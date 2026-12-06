public struct Question: Equatable {
    public let prompt: String
    public let choices: [String]
    public let answer: Int

    public init(_ prompt: String, _ choices: [String], _ answer: Int) {
        precondition(choices.indices.contains(answer))
        self.prompt = prompt
        self.choices = choices
        self.answer = answer
    }
}

public struct Quiz {
    public let questions: [Question]
    public private(set) var index = 0
    public private(set) var selection: Int?
    public private(set) var scores = [0, 0]
    public private(set) var outcome: Outcome = .playing

    public init(_ questions: [Question]) {
        precondition(!questions.isEmpty && questions.count % 2 == 0)
        self.questions = questions
    }

    public var turn: Player { index.isMultiple(of: 2) ? .one : .two }
    public var question: Question { questions[index] }
    public func score(_ player: Player) -> Int { scores[player.rawValue] }

    @discardableResult
    public mutating func answer(_ choice: Int) -> Bool {
        guard outcome == .playing, selection == nil, question.choices.indices.contains(choice) else {
            return false
        }
        selection = choice
        if choice == question.answer { scores[turn.rawValue] += 1 }
        return true
    }

    public mutating func advance() {
        guard outcome == .playing, selection != nil else { return }
        if index + 1 == questions.count {
            outcome = scores[0] == scores[1] ? .draw : .won(scores[0] > scores[1] ? .one : .two)
        } else {
            index += 1
            selection = nil
        }
    }
}
