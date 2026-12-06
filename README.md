# Matchup

Matchup is an offline game collection for two people sharing one iPhone or iPad. It takes you from the home screen to a quick game in one tap, and includes a searchable library, favorites, recent games, local player names, and a scoreboard.

## Run the app

Open `Matchup.xcodeproj` in Xcode 16 or later. Select the **Matchup** scheme, choose an iPhone or iPad simulator on iOS 17 or later, and press Run. For a physical device, select your own signing team. The initial bundle identifier is `com.louis2495.matchup`.

The app has no external packages, accounts, network requests, Game Center, or required permissions. Questions, drawing prompts, and game visuals are part of the app. Match history, preferences, and favorites use local UserDefaults storage. Guest player names are available immediately.

## Games

| Category | Titles |
| --- | --- |
| Classic | Tic-Tac-Toe, Checkers, Chess, Connect 4, Dots and Boxes, Battleship, Mancala, Reversi / Othello, Gomoku (Five in a Row), Backgammon |
| Reflex | Reaction Time Challenge, Color Reflex, Stop the Timer, Memory Flash, Reflex Duel |
| Drawing | Draw and Guess, One-Line Drawing Challenge, Copy My Drawing, Complete My Drawing, Pictionary |
| Word Games | Hangman, Categories, Unscramble the Word Race, Guess the Word (20 Questions), Longest Word Challenge |
| Trivia | General Knowledge Trivia, Geography Quiz, Movie Trivia, Music Trivia, Sports Trivia, History Trivia, Science Trivia, Guess the Flag, Guess the Country From Its Shape, Guess the Logo, Guess the Movie From Emojis, Finish the Famous Quote, Guess the Song, True or False Battle |
| Brain Games | Math Battle |
| Party Games | Two Truths and a Lie, Who Knows More About the Other Person?, Would You Rather?, Rank These Things, Debate Battle |
| Arcade | Air Hockey, Pong, Mini Golf, Pool / 8-Ball |

Each game shows its rule variant before play. Backgammon uses single games without a doubling cube. Pool uses a simplified scratch reset and turn rules. Some party and word rounds use shared judging. Guess the Song uses original text clues for traditional songs. Guess the Logo uses simplified vector drawings for identification. Country outlines are stylized. Flags use the system’s emoji glyphs.

## Development and validation

The app compiles the dependency-free `Sources/MatchupCore` with its SwiftUI views. Swift Package Manager exposes the same rules for portable tests.

```sh
swift test
xcodebuild -project Matchup.xcodeproj -scheme Matchup \
  -destination 'generic/platform=iOS Simulator' CODE_SIGNING_ALLOWED=NO build
```

CI runs both commands on macOS, then launches the iPhone simulator for two smoke tests. To run those tests locally, select an installed iPhone simulator and press Command-U in Xcode. Unit tests cover representative board wins and draws, chess special moves, checkers captures, fleet setup and sinking, backgammon movement, timers, physics, quiz scoring, and the match history format.

## Release follow-through

- Verify a clean iOS build, simulator launch, and physical iPhone and iPad play. In Airplane Mode with Wi-Fi off, open the library and complete and rematch games from each category.
- Check two-finger arcade play, drawing gestures, private handoffs, VoiceOver, large text, rotations, and persistence after force-quit. Confirm system sound behavior with the device’s silent setting.
- Choose signing and distribution settings, confirm the bundle identifier, and prepare App Store screenshots, the age questionnaire, support and privacy URLs, and trademark review for logo clues.
- The included privacy manifest declares local UserDefaults access and no tracking or data collection. Confirm answers in App Store Connect against the build being shipped.

## App Store description draft

**Matchup — Two players, one screen**

Got a few minutes together? Open Matchup and pick a game. Play Chess or Connect 4, test your reflexes, draw a secret prompt, challenge each other to trivia, or take on a quick round of Pong. Explore 49 games made for sharing one iPhone or iPad.

Favorite the games you love, see who’s ahead on your local scoreboard, and start a rematch with a tap. Matchup is made for flights, road trips, and lazy afternoons. It plays offline with no sign-in required.
