import SwiftUI
#if canImport(MatchupCore)
import MatchupCore
#endif

struct ReflexGame: View {
    let game: Game
    let names: [String]
    let update: (Player, [Int], Outcome) -> Void

    private enum Phase: Equatable { case ready, wait, active, showPattern, replay, review }
    private let clock = ContinuousClock()
    private let colors: [Color] = [lemon, coral, violet, Color(red: 0.13, green: 0.66, blue: 0.57)]
    private let labels = ["Yellow", "Pink", "Purple", "Teal"]
    @State private var phase: Phase = .ready
    @State private var player: Player = .one
    @State private var scores = [0, 0]
    @State private var round = 1
    @State private var target = 0
    @State private var started: ContinuousClock.Instant?
    @State private var task: Task<Void, Never>?
    @State private var firstTime: Int?
    @State private var sequence: [Int] = []
    @State private var flash: Int?
    @State private var replayIndex = 0
    @State private var message = ""
    @State private var raceWinner: Player?
    @Environment(\.scenePhase) private var scenePhase

    private var simultaneous: Bool { game == .reaction || game == .colorReflex }

    var body: some View {
        VStack(spacing: 14) {
            Text(simultaneous ? "First to 3" : "Round \(round) of 3").font(.subheadline.bold())
            switch phase {
            case .ready:
                Text(simultaneous ? "Take your sides" : "Pass to \(names[player.rawValue])")
                    .font(.title2.bold())
                Button(game == .stopTimer ? "Start timer" : "I’m ready", action: begin)
                    .buttonStyle(.borderedProminent)
            case .wait, .active:
                if game == .colorReflex && phase == .active {
                    Label(labels[target], systemImage: "circle.fill")
                        .font(.title2.bold())
                        .padding(10)
                        .foregroundStyle(ink)
                        .background(colors[target], in: Capsule())
                } else {
                    Text(phase == .wait ? "Wait…" : game == .stopTimer ? "Timer running" : "GO!")
                        .font(.largeTitle.bold())
                }
                if simultaneous {
                    ViewThatFits {
                        HStack { zone(.one); zone(.two) }
                        VStack { zone(.one); zone(.two) }
                    }
                } else {
                    tapButton(game == .stopTimer ? "Stop" : "Tap", color: player.tint) { tap(player) }
                }
            case .showPattern, .replay:
                Text(phase == .showPattern ? "Watch the pattern" : "Repeat the pattern")
                    .font(.title2.bold())
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())]) {
                    ForEach(colors.indices, id: \.self) { index in
                        tapButton(labels[index], color: flash == index || phase == .replay ? colors[index] : .gray) {
                            repeatColor(index)
                        }
                        .disabled(phase == .showPattern)
                    }
                }
            case .review:
                Text(message).font(.title2.bold()).multilineTextAlignment(.center)
                Button(isFinished ? "See results" : "Continue", action: advance)
                    .buttonStyle(.borderedProminent)
            }
        }
        .controlSize(.large)
        .tint(violet)
        .frame(maxWidth: .infinity)
        .padding(15)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 22))
        .onDisappear { task?.cancel() }
        .onChange(of: scenePhase) { _, value in
            guard value != .active, phase != .review else { return }
            task?.cancel()
            phase = .ready
        }
    }

    private var isFinished: Bool {
        if simultaneous { return raceWinner != nil }
        return player == .two && round == 3
    }

    private func zone(_ owner: Player) -> some View {
        VStack(spacing: 6) {
            Text(names[owner.rawValue]).font(.headline)
            if game == .colorReflex {
                ForEach(colors.indices, id: \.self) { index in
                    tapButton(labels[index], color: colors[index]) { tap(owner, color: index) }
                }
            } else {
                tapButton("Tap", color: owner.tint) { tap(owner) }
            }
        }
        .padding(8)
        .frame(maxWidth: .infinity)
        .background(owner.tint.opacity(0.13), in: RoundedRectangle(cornerRadius: 15))
    }

    private func tapButton(_ title: String, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title).font(.headline).frame(maxWidth: .infinity, minHeight: 45)
                .padding(.horizontal, 5)
                .foregroundStyle(color == violet || color == coral ? Color.white : ink)
                .background(color, in: RoundedRectangle(cornerRadius: 11))
        }
        .buttonStyle(.plain)
    }

    private func begin() {
        task?.cancel()
        if game == .stopTimer {
            started = clock.now
            phase = .active
        } else if game == .memoryFlash {
            if player == .one { sequence = (0..<(round + 2)).map { _ in Int.random(in: 0..<4) } }
            replayIndex = 0
            phase = .showPattern
            task = Task { @MainActor in
                do {
                    for index in sequence {
                        try await Task.sleep(for: .milliseconds(300))
                        flash = index
                        try await Task.sleep(for: .milliseconds(550))
                        flash = nil
                    }
                    phase = .replay
                } catch { flash = nil }
            }
        } else {
            phase = .wait
            target = Int.random(in: 0..<4)
            task = Task { @MainActor in
                do {
                    try await Task.sleep(for: .milliseconds(Int.random(in: 1600...4500)))
                    started = clock.now
                    phase = .active
                } catch {}
            }
        }
    }

    private func tap(_ owner: Player, color: Int? = nil) {
        guard phase == .wait || phase == .active else { return }
        task?.cancel()
        if simultaneous {
            let fault = phase == .wait || (game == .colorReflex && color != target)
            let winner = fault ? owner.opponent : owner
            scores[winner.rawValue] += 1
            if scores[winner.rawValue] == 3 { raceWinner = winner }
            message = "\(names[winner.rawValue]) takes the round!"
            phase = .review
            update(winner, scores, .playing)
        } else if phase == .wait {
            reviewTiming(nil)
        } else if let started {
            let elapsed = Timing.milliseconds(started.duration(to: clock.now))
            reviewTiming(game == .stopTimer ? Timing.tenSecondError(elapsed) : elapsed)
        }
    }

    private func reviewTiming(_ time: Int?) {
        let measurement = time.map { "\($0) ms" } ?? "False start"
        message = game == .stopTimer ? "Off by \(measurement)" : measurement
        if player == .one {
            firstTime = time
        } else if let winner = Timing.winner(first: firstTime, second: time) {
            scores[winner.rawValue] += 1
            message += "\n\(names[winner.rawValue]) takes the round"
        }
        phase = .review
        update(player, scores, .playing)
    }

    private func repeatColor(_ index: Int) {
        guard phase == .replay else { return }
        if sequence[replayIndex] == index {
            replayIndex += 1
            if replayIndex < sequence.count { return }
        }
        scores[player.rawValue] += replayIndex
        message = "\(replayIndex) of \(sequence.count) correct"
        phase = .review
        update(player, scores, .playing)
    }

    private func advance() {
        if isFinished {
            let outcome: Outcome = scores[0] == scores[1] ? .draw : .won(scores[0] > scores[1] ? .one : .two)
            update(player, scores, outcome)
        } else {
            if !simultaneous {
                if player == .two { round += 1 }
                player = player.opponent
            }
            phase = .ready
            update(player, scores, .playing)
        }
    }
}
