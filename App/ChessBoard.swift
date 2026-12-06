import SwiftUI
#if canImport(MatchupCore)
import MatchupCore
#endif

struct ChessBoard: View {
    @Binding var chess: Chess
    let moved: () -> Void
    @State private var selected: Position?
    @State private var pending: Position?

    var body: some View {
        let destinations = selected.map { chess.destinations(from: $0) } ?? []
        VStack(spacing: 3) {
            if chess.inCheck {
                Label("Check", systemImage: "exclamationmark.circle.fill").font(.headline)
            }
            ForEach(0..<8, id: \.self) { row in
                HStack(spacing: 3) {
                    ForEach(0..<8, id: \.self) { column in
                        cell(Position(row, column), destinations: destinations)
                    }
                }
            }
        }
        .frame(maxWidth: 480)
        .confirmationDialog("Promote pawn", isPresented: Binding(
            get: { pending != nil }, set: { if !$0 { pending = nil } }
        ), titleVisibility: .visible) {
            ForEach(Chess.promotions, id: \.self) { kind in
                Button(name(kind)) {
                    if let source = selected, let target = pending { play(source, target, promotion: kind) }
                }
            }
        }
    }

    private func cell(_ position: Position, destinations: [Position]) -> some View {
        let piece = chess[position]
        let legal = destinations.contains(position)
        return Button {
            if let selected, legal {
                if chess[selected]?.kind == .pawn && (position.row == 0 || position.row == 7) {
                    pending = position
                } else { play(selected, position) }
            } else if piece?.player == chess.turn {
                selected = position
            }
        } label: {
            ZStack {
                RoundedRectangle(cornerRadius: 5)
                    .fill(selected == position ? lemon : Game.chess.color.opacity((position.row + position.column).isMultiple(of: 2) ? 0.23 : 0.56))
                if let piece {
                    GeometryReader { cell in
                        Text(String(["♟", "♞", "♝", "♜", "♛", "♚"][piece.kind.rawValue]))
                            .font(.system(size: cell.size.width * 0.76))
                            .foregroundStyle(piece.player.tint)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                    }
                }
                if legal { Circle().strokeBorder(chess.turn.tint, lineWidth: 2).padding(piece == nil ? 10 : 1) }
            }
            .aspectRatio(1, contentMode: .fit)
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("chess-\(position.row)-\(position.column)")
        .accessibilityLabel(piece.map { "Player \($0.player.rawValue + 1) \(name($0.kind))" } ?? "Empty")
        .accessibilityHint("Row \(position.row + 1), column \(position.column + 1)")
    }

    private func play(_ source: Position, _ target: Position, promotion: ChessKind = .queen) {
        if chess.play(from: source, to: target, promotion: promotion) {
            selected = nil
            pending = nil
            moved()
        }
    }

    private func name(_ kind: ChessKind) -> String {
        ["Pawn", "Knight", "Bishop", "Rook", "Queen", "King"][kind.rawValue]
    }
}
