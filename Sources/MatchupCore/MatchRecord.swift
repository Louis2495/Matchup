import Foundation

public struct MatchRecord: Codable, Identifiable, Equatable {
    public let id: UUID
    public let gameID: String
    public let winner: Player?
    public let names: [String]
    public let scores: [Int]
    public let duration: Int
    public let date: Date

    public init(gameID: String, winner: Player?, names: [String], scores: [Int], duration: Int,
                id: UUID = UUID(), date: Date = Date()) {
        self.gameID = gameID
        self.winner = winner
        self.names = names
        self.scores = scores
        self.duration = duration
        self.id = id
        self.date = date
    }
}
