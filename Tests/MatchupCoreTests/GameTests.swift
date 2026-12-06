import XCTest
@testable import MatchupCore

final class GameTests: XCTestCase {
    func testTicTacToeWinsAndRejectsMovesAfterCompletion() {
        var game = GridGame(.ticTacToe)
        for position in [Position(0, 0), Position(1, 0), Position(0, 1), Position(1, 1), Position(0, 2)] {
            XCTAssertTrue(game.play(position))
        }
        XCTAssertEqual(game.outcome, .won(.one))
        XCTAssertFalse(game.play(Position(2, 0)))
        XCTAssertEqual(GridGame(.ticTacToe).outcome, .playing)
    }

    func testTicTacToeDrawAndTurnSwitching() {
        var game = GridGame(.ticTacToe)
        let moves = [Position(0, 0), Position(0, 1), Position(0, 2),
                     Position(1, 1), Position(1, 0), Position(1, 2),
                     Position(2, 1), Position(2, 0), Position(2, 2)]
        XCTAssertFalse(game.play(Position(3, 0)))
        for (index, move) in moves.enumerated() {
            XCTAssertEqual(game.turn, index.isMultiple(of: 2) ? .one : .two)
            XCTAssertTrue(game.play(move))
        }
        XCTAssertEqual(game.outcome, .draw)
    }

    func testConnectFourDropsAndWinsOnDiagonal() {
        var game = GridGame(.connectFour)
        for column in [0, 1, 1, 2, 5, 2, 2, 3, 5, 3, 6, 3, 3] {
            XCTAssertTrue(game.play(Position(0, column)))
        }
        XCTAssertEqual(game[Position(5, 0)], .one)
        XCTAssertEqual(game[Position(2, 3)], .one)
        XCTAssertEqual(game.outcome, .won(.one))
    }

    func testGomokuRequiresFive() {
        var game = GridGame(.gomoku)
        for column in 0..<4 {
            XCTAssertTrue(game.play(Position(7, column)))
            XCTAssertTrue(game.play(Position(9, column)))
        }
        XCTAssertEqual(game.outcome, .playing)
        XCTAssertTrue(game.play(Position(7, 4)))
        XCTAssertEqual(game.outcome, .won(.one))
    }

    func testReversiFlipsAndFinishes() {
        var game = GridGame(.reversi)
        XCTAssertFalse(game.play(Position(0, 0)))
        XCTAssertTrue(game.play(Position(2, 3)))
        XCTAssertEqual(game[Position(3, 3)], .one)
        for _ in 0..<60 where game.outcome == .playing {
            let move = (0..<8).flatMap { row in (0..<8).map { Position(row, $0) } }.first(where: game.isLegal)
            guard let move else { return XCTFail("No move in an active round") }
            XCTAssertTrue(game.play(move))
        }
        XCTAssertNotEqual(game.outcome, .playing)
    }

    func testMancalaExtraTurnAndSeedConservation() {
        var game = Mancala()
        XCTAssertFalse(game.play(8))
        XCTAssertTrue(game.play(2))
        XCTAssertEqual(game.score(.one), 1)
        XCTAssertEqual(game.turn, .one)
        for _ in 0..<150 where game.outcome == .playing {
            guard let pit = game.pits.indices.first(where: game.isLegal) else { return XCTFail("No legal pit") }
            XCTAssertTrue(game.play(pit))
            XCTAssertEqual(game.pits.reduce(0, +), 48)
        }
        XCTAssertNotEqual(game.outcome, .playing)
        XCTAssertEqual(game.score(.one) + game.score(.two), 48)
    }

    func testDotsAwardsBoxAndExtraTurn() {
        var game = Dots()
        XCTAssertFalse(game.play(Edge(row: 4, column: 0, vertical: false)))
        XCTAssertTrue(game.play(Edge(row: 0, column: 0, vertical: false)))
        XCTAssertTrue(game.play(Edge(row: 1, column: 0, vertical: false)))
        XCTAssertTrue(game.play(Edge(row: 0, column: 0, vertical: true)))
        XCTAssertTrue(game.play(Edge(row: 0, column: 1, vertical: true)))
        XCTAssertEqual(game.score(.two), 1)
        XCTAssertEqual(game.turn, .two)
        XCTAssertFalse(game.play(Edge(row: 0, column: 1, vertical: true)))
    }

    func testCheckersRequiresCapture() {
        var game = Checkers()
        XCTAssertEqual(game.score(.one), 12)
        XCTAssertFalse(game.play(from: Position(2, 1), to: Position(3, 0)))
        XCTAssertTrue(game.play(from: Position(5, 0), to: Position(4, 1)))
        XCTAssertTrue(game.play(from: Position(2, 3), to: Position(3, 2)))
        XCTAssertFalse(game.play(from: Position(5, 2), to: Position(4, 3)))
        XCTAssertTrue(game.play(from: Position(4, 1), to: Position(2, 3)))
        XCTAssertEqual(game.score(.two), 11)
        XCTAssertNil(game[Position(3, 2)])
    }

    func testQuizLocksAnswersAndRecordsWinner() {
        let questions = [Question("One plus one?", ["One", "Two"], 1), Question("Two plus two?", ["Four", "Two"], 0)]
        var quiz = Quiz(questions)
        quiz.advance()
        XCTAssertEqual(quiz.index, 0)
        XCTAssertTrue(quiz.answer(1))
        XCTAssertFalse(quiz.answer(0))
        quiz.advance()
        XCTAssertEqual(quiz.turn, .two)
        XCTAssertTrue(quiz.answer(1))
        quiz.advance()
        XCTAssertEqual(quiz.outcome, .won(.one))
        XCTAssertEqual(quiz.scores, [1, 0])
    }
}

extension GameTests {
    func testChessFoolsMateAndIllegalMoves() {
        var chess = Chess()
        XCTAssertFalse(chess.play(from: Position(7, 0), to: Position(5, 0)))
        XCTAssertTrue(chess.play(from: Position(6, 5), to: Position(5, 5)))
        XCTAssertTrue(chess.play(from: Position(1, 4), to: Position(3, 4)))
        XCTAssertTrue(chess.play(from: Position(6, 6), to: Position(4, 6)))
        XCTAssertTrue(chess.play(from: Position(0, 3), to: Position(4, 7)))
        XCTAssertEqual(chess.outcome, .won(.two))
    }

    func testChessEnPassant() {
        var chess = Chess()
        for (source, target) in [(Position(6, 4), Position(4, 4)), (Position(1, 0), Position(2, 0)),
                                 (Position(4, 4), Position(3, 4)), (Position(1, 3), Position(3, 3)),
                                 (Position(3, 4), Position(2, 3))] {
            XCTAssertTrue(chess.play(from: source, to: target))
        }
        XCTAssertNil(chess[Position(3, 3)])
        XCTAssertEqual(chess[Position(2, 3)]?.player, .one)
    }

    func testChessCastling() {
        var chess = Chess()
        for (source, target) in [(Position(7, 6), Position(5, 5)), (Position(1, 0), Position(2, 0)),
                                 (Position(6, 4), Position(5, 4)), (Position(2, 0), Position(3, 0)),
                                 (Position(7, 5), Position(6, 4)), (Position(1, 7), Position(2, 7)),
                                 (Position(7, 4), Position(7, 6))] {
            XCTAssertTrue(chess.play(from: source, to: target))
        }
        XCTAssertEqual(chess[Position(7, 5)]?.kind, .rook)
        XCTAssertEqual(chess[Position(7, 6)]?.kind, .king)
    }
}

extension GameTests {
    func testFleetPlacementTurnsAndSinkToWin() {
        var fleet = Fleet()
        XCTAssertFalse(fleet.fire(at: Position(0, 0)))
        XCTAssertFalse(fleet.place(at: Position(0, 8), vertical: false))
        for player in Player.allCases {
            XCTAssertEqual(fleet.turn, player)
            for row in Fleet.lengths.indices {
                XCTAssertTrue(fleet.place(at: Position(row, 0), vertical: false))
            }
        }
        XCTAssertFalse(fleet.settingUp)
        var miss = 0
        for (row, length) in Fleet.lengths.enumerated() {
            for column in 0..<length {
                let square = Position(row, column)
                XCTAssertTrue(fleet.fire(at: square))
                if column + 1 == length { XCTAssertEqual(fleet.shot(at: square, by: .one), .sunk) }
                if fleet.outcome == .playing {
                    XCTAssertTrue(fleet.fire(at: Position(5 + miss / 10, miss % 10)))
                    miss += 1
                }
            }
        }
        XCTAssertEqual(fleet.outcome, .won(.one))
    }
}

extension GameTests {
    func testBackgammonOpeningTurnAndMovement() {
        var game = Backgammon()
        XCTAssertEqual(game.points.reduce(0) { $0 + abs($1) }, 30)
        XCTAssertFalse(game.roll(3, 3))
        XCTAssertTrue(game.roll(3, 4))
        XCTAssertEqual(game.turn, .two)
        XCTAssertFalse(game.roll(6, 5))
        let first = game.legalMoves.first!
        XCTAssertTrue(game.play(first))
        XCTAssertEqual(game.dice.count, 1)
        XCTAssertTrue(game.play(game.legalMoves.first!))
        XCTAssertEqual(game.turn, .one)
        XCTAssertTrue(game.roll(5, 5))
        XCTAssertEqual(game.dice.count, 4)
    }

    func testPongReachesFivePoints() {
        var game = Arcade(.pong)
        game.moveHandle(.two, to: Vector(50, 50))
        for point in 1...5 {
            game.moveHandle(.two, to: Vector(40, 50))
            game.serve(verticalSign: -1, horizontal: 0)
            for _ in 0..<180 { game.step(1.0 / 120) }
            XCTAssertEqual(game.scores, [point, 0])
        }
        XCTAssertEqual(game.outcome, .won(.one))
    }

    func testAirHockeyScoresThroughGoal() {
        var game = Arcade(.hockey)
        game.moveHandle(.two, to: Vector(45, 55))
        game.serve(verticalSign: -1, horizontal: 0)
        for _ in 0..<300 { game.step(1.0 / 120) }
        XCTAssertEqual(game.scores, [1, 0])
        XCTAssertTrue(game.serving)
    }

    func testMiniGolfCountsStrokeAndAlternates() {
        var game = Arcade(.golf)
        XCTAssertFalse(game.shoot(pull: Vector(0, 1)))
        XCTAssertTrue(game.shoot(pull: Vector(0, 15)))
        XCTAssertFalse(game.shoot(pull: Vector(0, 15)))
        for _ in 0..<500 { game.step(1.0 / 120) }
        XCTAssertEqual(game.turn, .two)
        XCTAssertEqual(game.scores, [1, 0])
        XCTAssertTrue(game.aiming)
    }

    func testPoolHasFullRackAndMissSwitchesTurns() {
        var game = Arcade(.pool)
        XCTAssertEqual(Set(game.balls.map(\.id)), Set(0...15))
        XCTAssertTrue(game.shoot(pull: Vector(-20, 0)))
        for _ in 0..<600 { game.step(1.0 / 120) }
        XCTAssertEqual(game.turn, .two)
        XCTAssertTrue(game.aiming)
        XCTAssertEqual(game.notice, "Foul · turn passes")
    }
}

extension GameTests {
    func testTimedAttemptsAndFalseStarts() {
        XCTAssertEqual(Timing.milliseconds(.seconds(9) + .milliseconds(750)), 9750)
        XCTAssertEqual(Timing.tenSecondError(9700), 300)
        XCTAssertEqual(Timing.tenSecondError(10500), 500)
        XCTAssertEqual(Timing.winner(first: 300, second: 500), .one)
        XCTAssertEqual(Timing.winner(first: nil, second: 220), .two)
        XCTAssertNil(Timing.winner(first: 210, second: 210))
        XCTAssertNil(Timing.winner(first: nil, second: nil))
    }

    func testMatchHistoryPersistsThroughUserDefaults() throws {
        let suite = "MatchupTests.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let records = [
            MatchRecord(gameID: "Connect 4", winner: .two, names: ["Ali", "Sam"], scores: [0, 1], duration: 75),
            MatchRecord(gameID: "Pong", winner: nil, names: ["Ali", "Sam"], scores: [3, 3], duration: 270)
        ]
        defaults.set(try JSONEncoder().encode(records), forKey: "history")
        let reopened = try XCTUnwrap(UserDefaults(suiteName: suite))
        let data = try XCTUnwrap(reopened.data(forKey: "history"))
        XCTAssertEqual(try JSONDecoder().decode([MatchRecord].self, from: data), records)
    }
}
