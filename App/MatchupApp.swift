import SwiftUI
#if canImport(MatchupCore)
import MatchupCore
#endif

let ink = Color(red: 0.13, green: 0.09, blue: 0.23)
let violet = Color(red: 0.35, green: 0.24, blue: 0.79)
let coral = Color(red: 0.79, green: 0.22, blue: 0.40)
let lemon = Color(red: 1, green: 0.86, blue: 0.40)
let night = Color(red: 0.12, green: 0.09, blue: 0.21)
let cream = Color(red: 1, green: 0.97, blue: 0.91)

extension Player {
    var tint: Color { self == .one ? violet : coral }
    var mark: String { self == .one ? "×" : "○" }
}

@main
struct MatchupApp: App {
    @AppStorage("theme") private var theme = "System"

    var body: some Scene {
        WindowGroup {
            RootView()
                .preferredColorScheme(theme == "Dark" ? .dark : theme == "Light" ? .light : nil)
        }
    }
}

struct RootView: View {
    @Environment(\.colorScheme) private var appearance
    @AppStorage("favorites") private var favoriteData = Data()
    @AppStorage("recent") private var recentData = Data()
    @AppStorage("history") private var historyData = Data()
    @AppStorage("name1") private var firstName = ""
    @AppStorage("name2") private var secondName = ""
    @AppStorage("sound") private var sound = true
    @AppStorage("haptics") private var haptics = true
    @AppStorage("theme") private var theme = "System"
    @AppStorage("difficulty") private var difficulty = "Any"
    @State private var tab: Tab = .home
    @State private var selected: Game?
    @State private var active: Game?
    @State private var queuedGame: Game?
    @State private var search = ""
    @State private var category: Category?
    @State private var favoriteOnly = false
    @State private var sortByName = false

    enum Tab: String, CaseIterable {
        case home = "Home", library = "Library", scores = "Scores", settings = "Settings"
        var icon: String {
            switch self {
            case .home: return "house.fill"
            case .library: return "square.grid.2x2.fill"
            case .scores: return "trophy.fill"
            case .settings: return "gearshape.fill"
            }
        }
    }

    private var favorites: [Game] { decode(favoriteData) }
    private var recent: [Game] { decode(recentData) }
    private var history: [MatchRecord] { decode(historyData) }
    private var names: [String] {
        [firstName, secondName].enumerated().map { index, name in
            let cleaned = name.trimmingCharacters(in: .whitespacesAndNewlines)
            return cleaned.isEmpty ? "Player \(index + 1)" : String(cleaned.prefix(32))
        }
    }
    private func decode<T: Decodable>(_ data: Data) -> [T] {
        (try? JSONDecoder().decode([T].self, from: data)) ?? []
    }
    private func encode<T: Encodable>(_ items: [T]) -> Data {
        (try? JSONEncoder().encode(items)) ?? Data()
    }
    private func favorite(_ game: Game) {
        favoriteData = encode(favorites.contains(game) ? favorites.filter { $0 != game } : favorites + [game])
    }
    private func start(_ game: Game) {
        recentData = encode([game] + recent.filter { $0 != game })
        active = game
    }
    private func startQueuedGame() {
        if let game = queuedGame {
            queuedGame = nil
            start(game)
        }
    }
    private func random(excluding game: Game? = nil) -> Game {
        Game.allCases.filter { $0 != game }.randomElement() ?? .ticTacToe
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                switch tab {
                case .home: home
                case .library: library
                case .scores: scoreboard
                case .settings: settings
                }
            }
            .frame(maxWidth: 760)
            .padding(.horizontal, 22)
            .padding(.vertical, 20)
            .frame(maxWidth: .infinity)
        }
        .background((appearance == .dark ? night : cream).ignoresSafeArea())
        .safeAreaInset(edge: .bottom, spacing: 0) { tabBar }
        .sheet(item: $selected, onDismiss: startQueuedGame) { game in
            detail(game)
        }
        .fullScreenCover(item: $active, onDismiss: startQueuedGame) { game in
            MatchView(game: game, names: names, haptics: haptics, sound: sound) { record in
                historyData = encode([record] + history)
            } exit: { next in
                if next { queuedGame = random(excluding: game) }
                tab = .library
                active = nil
            }
        }
    }

    private var tabBar: some View {
        HStack {
            ForEach(Tab.allCases, id: \.self) { item in
                Button {
                    tab = item
                } label: {
                    VStack(spacing: 5) {
                        Image(systemName: item.icon).font(.system(size: 18, weight: .semibold))
                        Text(item.rawValue).font(.caption2.weight(.bold))
                    }
                    .frame(maxWidth: .infinity, minHeight: 53)
                    .foregroundStyle(tab == item ? (appearance == .dark ? lemon : violet) : .secondary)
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(tab == item ? .isSelected : [])
            }
        }
        .padding(.horizontal, 12)
        .background(.regularMaterial)
    }

    private var home: some View {
        Group {
            HStack(spacing: 10) {
                Image(systemName: "sparkles")
                    .font(.title3.bold())
                    .frame(width: 40, height: 40)
                    .foregroundStyle(ink)
                    .background(lemon, in: RoundedRectangle(cornerRadius: 14))
                Text("Matchup").font(.system(.title2, design: .rounded, weight: .black))
                Spacer()
                Label("Offline play", systemImage: "airplane")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
            }

            ViewThatFits(in: .horizontal) {
                HStack(alignment: .center, spacing: 20) {
                    heroCopy
                    Spacer(minLength: 0)
                    heroIllustration.frame(width: 145, height: 160)
                }
                VStack(alignment: .leading, spacing: 10) {
                    heroIllustration.frame(width: 115, height: 108).frame(maxWidth: .infinity)
                    heroCopy
                }
            }
            .padding(23)
            .foregroundStyle(.white)
            .background(violet, in: RoundedRectangle(cornerRadius: 30))

            HStack {
                Text("Pick a game").font(.system(.title2, design: .rounded, weight: .black))
                Spacer()
                Button("View library") { category = nil; favoriteOnly = false; search = ""; tab = .library }
                    .font(.subheadline.bold())
                    .foregroundStyle(appearance == .dark ? lemon : violet)
            }
            gameGrid([.ticTacToe, .connect, .dots, .checkers])

            HStack {
                Text("Categories").font(.system(.title2, design: .rounded, weight: .black))
                Spacer()
                Button {
                    selected = random()
                } label: {
                    Label("Surprise me", systemImage: "shuffle").font(.subheadline.bold())
                }
                .foregroundStyle(appearance == .dark ? lemon : violet)
            }
            filters(onHome: true)

            if !recent.isEmpty {
                Text("Recently played").font(.system(.title2, design: .rounded, weight: .black))
                gameGrid(Array(recent.prefix(4)))
            }
            if !favorites.isEmpty {
                Text("Favorites").font(.system(.title2, design: .rounded, weight: .black))
                gameGrid(favorites)
            }
        }
    }

    private var heroCopy: some View {
        VStack(alignment: .leading, spacing: 11) {
            Text("Good games.\nBetter together.")
                .font(.system(.largeTitle, design: .rounded, weight: .black))
                .fixedSize(horizontal: false, vertical: true)
                .layoutPriority(1)
            Text("Two players, one screen.").font(.subheadline.weight(.medium))
            Button {
                start(.ticTacToe)
            } label: {
                Label("Quick play", systemImage: "play.fill")
                    .font(.headline)
                    .padding(.horizontal, 17)
                    .frame(minHeight: 46)
                    .foregroundStyle(ink)
                    .background(lemon, in: Capsule())
                    .fixedSize()
            }
            .buttonStyle(.plain)
            .accessibilityHint("Starts Tic-Tac-Toe")
        }
    }

    private var heroIllustration: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 25)
                .fill(.black.opacity(0.20))
                .frame(width: 96, height: 94)
                .rotationEffect(.degrees(-16))
                .offset(x: -9, y: -8)
            RoundedRectangle(cornerRadius: 23)
                .fill(lemon)
                .frame(width: 90, height: 90)
                .overlay {
                    Image(systemName: "xmark").font(.system(size: 45, weight: .black, design: .rounded))
                        .foregroundStyle(ink)
                }
                .rotationEffect(.degrees(-16))
                .offset(x: -13, y: -14)
            RoundedRectangle(cornerRadius: 21)
                .fill(Game.ticTacToe.color)
                .frame(width: 75, height: 75)
                .overlay {
                    Circle().strokeBorder(ink, lineWidth: 9).frame(width: 39, height: 39)
                }
                .rotationEffect(.degrees(16))
                .offset(x: 29, y: 33)
            Image(systemName: "sparkle").font(.system(size: 24, weight: .bold))
                .foregroundStyle(.white).offset(x: 48, y: -48)
        }
        .accessibilityHidden(true)
    }

    private var library: some View {
        Group {
            HStack {
                Text("Game library").font(.system(.largeTitle, design: .rounded, weight: .black))
                Spacer()
                Menu {
                    Button("Featured order") { sortByName = false }
                    Button("Name A–Z") { sortByName = true }
                    Toggle("Favorites only", isOn: $favoriteOnly)
                    Picker("Difficulty", selection: $difficulty) {
                        ForEach(["Any", "Easy", "Medium", "Hard"], id: \.self) { Text($0) }
                    }
                } label: {
                    Image(systemName: "line.3.horizontal.decrease.circle.fill").font(.title2)
                        .frame(minWidth: 44, minHeight: 44)
                        .accessibilityLabel("Sort and filter")
                }
            }
            HStack {
                Image(systemName: "magnifyingglass").foregroundStyle(.secondary)
                TextField("Search games", text: $search)
            }
            .padding(14)
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 15))
            filters()
            let matching = Game.allCases.filter {
                (category == nil || $0.category == category) &&
                (!favoriteOnly || favorites.contains($0)) &&
                (difficulty == "Any" || $0.difficulty == difficulty) &&
                (search.isEmpty || $0.rawValue.localizedCaseInsensitiveContains(search))
            }
            if matching.isEmpty {
                ContentUnavailableView("No games found", systemImage: "magnifyingglass",
                                       description: Text("Try another search or category."))
            } else {
                gameGrid(sortByName ? matching.sorted { $0.rawValue < $1.rawValue } : matching)
            }
        }
    }

    private func filters(onHome: Bool = false) -> some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack {
                ForEach([nil] + Category.allCases.map(Optional.some), id: \.self) { item in
                    let selected = !onHome && item == category
                    Button {
                        category = item
                        if onHome { favoriteOnly = false; search = ""; tab = .library }
                    } label: {
                        Text(item?.rawValue ?? "All Games").font(.subheadline.bold())
                            .padding(.horizontal, 15).frame(minHeight: 44)
                            .foregroundStyle(selected ? Color.white : Color.primary)
                            .background(selected ? AnyShapeStyle(violet) : AnyShapeStyle(Material.regular), in: Capsule())
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(selected ? .isSelected : [])
                }
            }
        }
    }

    private func gameGrid(_ games: [Game]) -> some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 135), spacing: 12)], spacing: 12) {
            ForEach(games) { game in
                Button {
                    selected = game
                } label: {
                    VStack(alignment: .leading, spacing: 9) {
                        GameArt(game: game).frame(height: 90)
                        Text(game.rawValue)
                            .font(.system(.subheadline, design: .rounded, weight: .heavy))
                            .foregroundStyle(.primary)
                            .fixedSize(horizontal: false, vertical: true)
                        Text(game.duration).font(.caption).foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                    .padding(9)
                    .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 21))
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("game-\(game.rawValue)")
            }
        }
    }

    private func detail(_ game: Game) -> some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    GameArt(game: game).frame(height: 195)
                    Text(game.rawValue).font(.system(.largeTitle, design: .rounded, weight: .black))
                    Text(game.description).font(.title3).foregroundStyle(.secondary)
                    HStack {
                        Label(game.duration, systemImage: "clock")
                        Label(game.difficulty, systemImage: "chart.bar")
                    }
                    .font(.subheadline.bold())
                    Text("How to play").font(.system(.title2, design: .rounded, weight: .heavy))
                    Text(game.instructions).font(.body)
                }
                .padding(22)
                .frame(maxWidth: 620)
                .frame(maxWidth: .infinity)
            }
            .background((appearance == .dark ? night : cream).ignoresSafeArea())
            .safeAreaInset(edge: .bottom) {
                Button {
                    queuedGame = game
                    selected = nil
                } label: {
                    Label("Start Game", systemImage: "play.fill").frame(maxWidth: 580, minHeight: 48)
                }
                .buttonStyle(.borderedProminent)
                .tint(violet)
                .padding(18)
                .frame(maxWidth: .infinity)
                .background(.regularMaterial)
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Close") { selected = nil } }
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        favorite(game)
                    } label: {
                        Image(systemName: favorites.contains(game) ? "heart.fill" : "heart")
                            .accessibilityLabel(favorites.contains(game) ? "Remove favorite" : "Add favorite")
                    }
                }
            }
        }
    }

    private var scoreboard: some View {
        Group {
            Text("Scoreboard").font(.system(.largeTitle, design: .rounded, weight: .black))
            HStack(spacing: 12) {
                ForEach(Player.allCases, id: \.self) { player in
                    VStack(alignment: .leading, spacing: 5) {
                        Text(names[player.rawValue]).font(.headline).lineLimit(1)
                        Text("\(history.filter { $0.winner == player }.count) wins")
                            .font(.system(.title2, design: .rounded, weight: .black))
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(16)
                    .foregroundStyle(.white)
                    .background(player.tint, in: RoundedRectangle(cornerRadius: 20))
                }
            }
            if history.isEmpty {
                ContentUnavailableView("No matches yet", systemImage: "trophy",
                                       description: Text("Finish a game to see it here."))
            }
            ForEach(history) { entry in
                HStack {
                    VStack(alignment: .leading) {
                        Text(entry.gameID).font(.headline)
                        Text(entry.winner.map { winner in
                            entry.names.indices.contains(winner.rawValue) ? "\(entry.names[winner.rawValue]) won" : "Player \(winner.rawValue + 1) won"
                        } ?? "Draw")
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    Text(entry.date, style: .date).font(.caption)
                }
                .padding(15)
                .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 17))
            }
        }
    }

    private var settings: some View {
        Group {
            Text("Settings").font(.system(.largeTitle, design: .rounded, weight: .black))
            VStack(alignment: .leading, spacing: 16) {
                Text("Players").font(.headline)
                TextField("Player 1", text: $firstName).textFieldStyle(.roundedBorder)
                TextField("Player 2", text: $secondName).textFieldStyle(.roundedBorder)
                Divider()
                Toggle("Sound", isOn: $sound)
                Toggle("Haptics", isOn: $haptics)
                Picker("Library difficulty", selection: $difficulty) {
                    ForEach(["Any", "Easy", "Medium", "Hard"], id: \.self) { Text($0) }
                }
                Picker("Appearance", selection: $theme) {
                    ForEach(["System", "Light", "Dark"], id: \.self) { Text($0) }
                }
            }
            .padding(18)
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 22))
            .tint(violet)
        }
    }
}

struct GameArt: View {
    let game: Game

    var body: some View {
        GeometryReader { geometry in
            let size = min(geometry.size.width, geometry.size.height)
            ZStack {
                game.color
                Circle().fill(.white.opacity(0.22))
                    .frame(width: size * 1.25)
                    .offset(x: size * 0.66, y: -size * 0.33)
                Circle().strokeBorder(ink.opacity(0.14), lineWidth: 2)
                    .frame(width: size * 0.64)
                    .offset(x: -size * 0.76, y: size * 0.43)
                Image(systemName: game.symbol)
                    .font(.system(size: size * 0.44, weight: .heavy, design: .rounded))
                    .rotationEffect(.degrees(-11))
                    .foregroundStyle(ink)
                    .shadow(color: .white.opacity(0.55), radius: 0, x: 2, y: 3)
                Image(systemName: "sparkle")
                    .font(.system(size: size * 0.19, weight: .bold))
                    .foregroundStyle(ink)
                    .offset(x: size * 0.40, y: -size * 0.23)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .clipped()
        }
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .accessibilityHidden(true)
    }
}
