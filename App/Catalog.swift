import SwiftUI

enum Category: String, CaseIterable {
    case classic = "Classic"
    case trivia = "Trivia"
    case drawing = "Drawing"
    case reflex = "Reflex"
    case word = "Word Games"
    case party = "Party Games"
    case arcade = "Arcade"
    case brain = "Brain Games"
}

enum Game: String, Identifiable, CaseIterable, Codable {
    case ticTacToe = "Tic-Tac-Toe"
    case checkers = "Checkers"
    case chess = "Chess"
    case battleship = "Battleship"
    case backgammon = "Backgammon"
    case hangman = "Hangman"
    case connect = "Connect 4"
    case dots = "Dots and Boxes"
    case mancala = "Mancala"
    case reversi = "Reversi / Othello"
    case gomoku = "Gomoku (Five in a Row)"
    case general = "General Knowledge Trivia"
    case geography = "Geography Quiz"
    case science = "Science Trivia"
    case math = "Math Battle"
    case drawGuess = "Draw and Guess"
    case oneLine = "One-Line Drawing Challenge"
    case copyDrawing = "Copy My Drawing"
    case completeDrawing = "Complete My Drawing"
    case pictionary = "Pictionary"
    case reaction = "Reaction Time Challenge"
    case colorReflex = "Color Reflex"
    case stopTimer = "Stop the Timer"
    case memoryFlash = "Memory Flash"
    case reflexDuel = "Reflex Duel"
    case trueFalse = "True or False Battle"

    case movies = "Movie Trivia"

    case music = "Music Trivia"

    case sports = "Sports Trivia"

    case history = "History Trivia"

    case flags = "Guess the Flag"
    case shapes = "Guess the Country From Its Shape"
    case logos = "Guess the Logo"

    case movieEmoji = "Guess the Movie From Emojis"

    case quotes = "Finish the Famous Quote"

    case songs = "Guess the Song"

    case categories = "Categories"
    case unscramble = "Unscramble the Word Race"
    case twenty = "Guess the Word (20 Questions)"
    case longest = "Longest Word Challenge"
    case twoTruths = "Two Truths and a Lie"
    case knowYou = "Who Knows More About the Other Person?"
    case wouldRather = "Would You Rather?"
    case rank = "Rank These Things"
    case debate = "Debate Battle"

    case airHockey = "Air Hockey"
    case pong = "Pong"
    case miniGolf = "Mini Golf"
    case pool = "Pool / 8-Ball"

    var id: String { rawValue }
    var category: Category {
        switch self {
        case .general, .geography, .science, .trueFalse, .movies, .music, .sports, .history, .flags, .shapes, .logos, .movieEmoji, .quotes, .songs: return .trivia
        case .math: return .brain
        case .airHockey, .pong, .miniGolf, .pool: return .arcade
        case .hangman, .categories, .unscramble, .twenty, .longest: return .word
        case .twoTruths, .knowYou, .wouldRather, .rank, .debate: return .party
        case .reaction, .colorReflex, .stopTimer, .memoryFlash, .reflexDuel: return .reflex
        case .drawGuess, .oneLine, .copyDrawing, .completeDrawing, .pictionary: return .drawing
        default: return .classic
        }
    }
    var symbol: String {
        switch self {
        case .movies: return "film.fill"
        case .music: return "music.note"
        case .sports: return "sportscourt.fill"
        case .history: return "hourglass"
        case .flags: return "flag.fill"
        case .shapes: return "map.fill"
        case .logos: return "seal.fill"
        case .movieEmoji: return "face.smiling.fill"
        case .quotes: return "quote.opening"
        case .songs: return "music.mic"
        case .categories: return "list.bullet"
        case .unscramble: return "textformat.abc"
        case .twenty: return "questionmark.bubble.fill"
        case .longest: return "textformat.size"
        case .twoTruths: return "theatermasks.fill"
        case .knowYou: return "person.2.fill"
        case .wouldRather: return "arrow.left.arrow.right"
        case .rank: return "list.number"
        case .debate: return "mic.fill"
        case .airHockey: return "circle.circle.fill"
        case .pong: return "rectangle.split.2x1"
        case .miniGolf: return "flag.checkered"
        case .pool: return "8.circle.fill"
        case .ticTacToe: return "number"
        case .checkers: return "checkerboard.rectangle"
        case .chess: return "crown.fill"
        case .battleship: return "ferry.fill"
        case .backgammon: return "dice.fill"
        case .hangman: return "character.textbox"
        case .connect: return "circle.grid.3x3.fill"
        case .dots: return "square.dotted"
        case .mancala: return "circle.hexagongrid.fill"
        case .reversi: return "circle.lefthalf.filled"
        case .gomoku: return "line.diagonal"
        case .general: return "lightbulb.fill"
        case .geography: return "globe.europe.africa.fill"
        case .science: return "atom"
        case .math: return "plus.forwardslash.minus"
        case .drawGuess: return "paintbrush.pointed.fill"
        case .oneLine: return "pencil.tip"
        case .copyDrawing: return "square.on.square"
        case .completeDrawing: return "scribble.variable"
        case .pictionary: return "photo.fill"
        case .reaction: return "bolt.fill"
        case .colorReflex: return "paintpalette.fill"
        case .stopTimer: return "stopwatch.fill"
        case .memoryFlash: return "square.grid.2x2.fill"
        case .reflexDuel: return "hand.tap.fill"
        case .trueFalse: return "checkmark.seal.fill"
        }
    }
    var color: Color {
        switch self {
        case .backgammon, .airHockey, .categories, .wouldRather, .movies, .ticTacToe, .trueFalse, .drawGuess, .reflexDuel: return Color(red: 0.97, green: 0.52, blue: 0.65)
        case .logos, .pong, .unscramble, .rank, .music, .connect, .science, .copyDrawing, .memoryFlash: return Color(red: 0.68, green: 0.62, blue: 0.99)
        case .quotes, .miniGolf, .twenty, .debate, .movieEmoji, .checkers, .general, .pictionary, .colorReflex: return Color(red: 0.99, green: 0.74, blue: 0.30)
        case .shapes, .pool, .longest, .sports, .dots, .geography, .oneLine, .reaction: return Color(red: 0.42, green: 0.84, blue: 0.70)
        case .songs, .twoTruths, .hangman, .history, .mancala, .math, .completeDrawing: return Color(red: 1, green: 0.59, blue: 0.38)
        case .knowYou, .battleship, .chess, .flags, .reversi, .gomoku, .stopTimer: return Color(red: 0.49, green: 0.78, blue: 0.99)
        }
    }
    var duration: String {
        switch self {
        case .ticTacToe: return "1–3 min"
        case .chess: return "15–45 min"
        case .backgammon: return "10–25 min"
        case .battleship: return "10–20 min"
        case .checkers, .gomoku, .reversi: return "8–15 min"
        default: return "3–8 min"
        }
    }
    var difficulty: String {
        switch self {
        case .chess, .backgammon: return "Hard"
        case .checkers, .reversi, .gomoku, .math: return "Medium"
        default: return "Easy"
        }
    }
    var description: String {
        switch self {
        case .movies: return "Go behind the scenes and test your movie knowledge."
        case .music: return "Play through questions about instruments and musical styles."
        case .sports: return "See who knows their way around the playing field."
        case .history: return "Jump through centuries of inventions and events."
        case .shapes: return "Recognize countries by their simplified outlines."
        case .logos: return "Match familiar marks to the brands behind them."
        case .flags: return "Match each flag to its country."
        case .movieEmoji: return "Decode a movie title from a string of emoji."
        case .quotes: return "Fill in the missing words in classic quotations."
        case .songs: return "Identify traditional tunes from their text clues."
        case .categories: return "Keep a category alive with new answers."
        case .unscramble: return "Race to unscramble a jumble of letters."
        case .twenty: return "Narrow down a secret word one question at a time."
        case .longest: return "Build the longest word from a shared rack."
        case .twoTruths: return "Tell three stories and hide the fib."
        case .knowYou: return "Find out how well you know each other."
        case .wouldRather: return "Choose between two delightfully awkward options."
        case .rank: return "Find out whether your priorities line up."
        case .debate: return "Make the case for opposite sides of a silly topic."
        case .airHockey: return "Flick a puck past your partner’s mallet."
        case .pong: return "Keep the rally alive with quick paddles."
        case .miniGolf: return "Take turns putting through three colorful courses."
        case .pool: return "Clear your group and finish with the eight ball."
        case .ticTacToe: return "Three in a row feels just as good as ever."
        case .backgammon: return "Roll the dice, race home, and bear off first."
        case .battleship: return "Hide your fleet and search the sea for your rival’s ships."
        case .hangman: return "Find the letters in your partner’s secret word."
        case .chess: return "Outmaneuver your opponent and mate the king."
        case .checkers: return "Jump the other side and crown your pieces."
        case .connect: return "Drop your discs and race to line up four."
        case .dots: return "Join the dots and claim the most squares."
        case .mancala: return "Sow seeds, plan captures, and fill your store."
        case .reversi: return "Flip the board one clever move at a time."
        case .gomoku: return "Find an opening and make a line of five."
        case .general: return "Go head-to-head on a little bit of everything."
        case .geography: return "Take a trip around the world from your seat."
        case .science: return "Put your curiosity to the test."
        case .math: return "Take turns solving quick arithmetic puzzles."
        case .drawGuess: return "Sketch a secret word and see if your partner can guess it."
        case .oneLine: return "Make something recognizable in one continuous stroke."
        case .copyDrawing: return "Study a sketch and recreate it from memory."
        case .completeDrawing: return "Turn somebody else’s starter lines into a picture."
        case .reaction: return "Two tap zones, one signal. Beat your partner to it."
        case .colorReflex: return "Find the matching color before your partner does."
        case .stopTimer: return "Count in your head and stop at exactly ten seconds."
        case .memoryFlash: return "Watch the lights, then repeat the sequence."
        case .reflexDuel: return "Take turns chasing the fastest reaction time."
        case .pictionary: return "Draw as many secret prompts as your partner can guess in a minute."
        case .trueFalse: return "Decide which surprising statements are true."
        }
    }
    var instructions: String {
        switch self {
        case .categories: return "Take turns naming a new item in the displayed category. You have 15 seconds. Your partner can challenge an invalid answer. A repeat, timeout, or successful challenge ends the round. First to three wins."
        case .unscramble: return "Each round starts with a jumble. Race to tap your side and claim the first guess. A correct answer earns you a point. A wrong answer gives your partner the point. First to three wins."
        case .twenty: return "Set a secret word. Your partner asks aloud and you mark Yes, No, or Maybe. They can submit one guess after up to 20 questions. A correct guess earns a point. Swap roles for the second word."
        case .longest: return "Each player privately submits a word with the letters shown, using each letter at most as often as it appears. Compare answers and agree whether each is a real word. The longer valid word wins the round. Play three racks."
        case .twoTruths: return "Privately enter two truths and one lie about yourself. Your partner chooses the lie from the three shuffled statements. A correct guess scores a point. Swap roles."
        case .knowYou: return "One player privately picks their favorite option. The other tries to predict their choice. A correct prediction earns one point. Alternate answers for six prompts."
        case .wouldRather: return "Each player privately chooses the option they prefer. Reveal both answers and talk about why. A match earns both players a point. Try all five dilemmas and see how often you agree."
        case .rank: return "Each player privately ranks four options from favorite to least favorite by tapping them in order. Reveal both lists. Earn a shared point for every option placed in the same position. Try three lists."
        case .debate: return "Player 1 argues for the claim and Player 2 argues against it. Each gets up to 30 seconds to speak. Agree on which argument was more persuasive. Most round wins across three topics wins."
        case .airHockey: return "Player 1 takes the bottom half and Player 2 takes the top. Drag a mallet around your half to deflect the puck through the goal. Tap Serve between points. First to five wins."
        case .pong: return "Player 1 takes the bottom and Player 2 takes the top. Drag sideways to move your paddle. Bounce near an edge to angle the ball. Score when your opponent misses. First to five wins."
        case .miniGolf: return "Drag backward and release to putt. Pull farther for more power. Alternate strokes until each player sinks their ball or uses twelve strokes. Fewest total strokes over three holes wins."
        case .pool: return "Drag back and release to shoot. The first legal pocket assigns solids or stripes. Hit your group first and pot one to keep your turn. Fouls pass the turn, and a scratched cue ball returns to the marked end of the table. Pot the eight ball after clearing your group to win. Pot it early or on a foul and you lose."
        case .ticTacToe: return "Take turns placing a mark. Three in a row, column, or diagonal wins. A full board without a line is a draw."
        case .backgammon: return "Roll for first turn and use both opening dice. Player 1 moves toward point 1 and Player 2 toward point 24. Use dice separately or combine them through legal stops. Doubles give four moves. Two enemy checkers block a point. Land on a lone rival to send it to the bar. Re-enter from the bar first. Once all your checkers are home, bear them off. First to bear off all fifteen wins. This is a single game without the doubling cube."
        case .battleship: return "Each player privately places five ships. Rotate then tap the top or left end to place a ship. Take turns firing at one square on the enemy grid. Red marks hits, a dot marks a miss, and dark squares mark a sunk ship. Sink the entire enemy fleet to win."
        case .hangman: return "Enter a secret word of 3 to 16 English letters, then pass the device. Your partner guesses letters until they solve it or make six mistakes. A solved word earns one point. Swap roles after the first word."
        case .chess: return "Tap one of your pieces to see legal moves. Checkmate wins. Castle by moving the king two squares toward its rook. Reach the far rank with a pawn to choose a promotion. Stalemate, insufficient material, threefold repetition and fifty moves without a capture or pawn move draw automatically."
        case .checkers: return "Move diagonally forward on dark squares. Jumps are mandatory. Keep jumping with the same piece when you can. Reach the far row to crown a king, which can move and jump backward. Crowning ends your turn. Win by leaving your opponent without a legal move. A position repeated three times or forty moves by each side without progress draws."
        case .connect: return "Tap a column to drop a disc. Connect four horizontally, vertically, or diagonally. A full board without a winner is a draw."
        case .dots: return "Add one line between adjacent dots. Draw the last edge of a box to claim it and go again. Claim the most boxes to win."
        case .mancala: return "Choose a pit on your side and sow its seeds counterclockwise, skipping your opponent’s store. Land in your store to go again. Land in an empty pit on your side opposite a filled pit to capture both. When a side empties, each player sweeps their remaining seeds into their store. Most seeds wins."
        case .reversi: return "Place a disc so an unbroken line of opposing discs is trapped between two of yours. Trapped discs flip. A player with no legal move passes automatically. When neither can move, most discs wins."
        case .gomoku: return "Take turns placing stones on the 15 × 15 board. A line of five or more wins. A full board without a line is a draw."
        case .drawGuess: return "Sketch your secret prompt without letters or numbers. Pass the device to the guesser. They get one choice from four answers. They earn a point for getting it right. Swap roles for the second round."
        case .oneLine: return "Sketch your secret prompt with one continuous stroke. Undo or clear to start the stroke over. Pass the device to the guesser for one choice from four answers. Swap roles after the guess."
        case .copyDrawing: return "Draw a reference for your partner. They study it, then recreate it with the reference hidden. Compare the two sketches and agree on a score from 0 to 3. Swap roles."
        case .completeDrawing: return "Draw a few starter lines. Your partner uses them to finish the picture without erasing the original. Agree on a creativity score from 0 to 3, then swap roles."
        case .pictionary: return "Draw the secret prompt without letters or numbers while your partner guesses aloud. Tap Got it for each correct guess or skip to reset the canvas. Switch artists after 60 seconds. The highest number of correct guesses wins."
        case .reaction: return "Each player takes a tap zone. When GO appears, the first tap wins the round. An early tap gives your partner the point. First to three wins."
        case .colorReflex: return "Each player uses their own color buttons. The first correct match wins the round. A wrong or early tap gives your partner the point. First to three wins."
        case .stopTimer: return "Each player gets three attempts. Start the hidden stopwatch and stop it as close to ten seconds as you can. Closest wins each round. Most points wins."
        case .memoryFlash: return "Watch the same sequence separately and tap it back in order. Each correct tap earns a point. A mistake ends that attempt. Play three rounds of increasing length."
        case .reflexDuel: return "Each player gets three solo attempts. Wait for GO, then tap. A false start forfeits the attempt. The faster valid time wins the round. Most points wins."
        default: return "Take turns choosing one answer. Each correct answer earns one point. Both players get the same number of questions. Most points wins."
        }
    }
}
