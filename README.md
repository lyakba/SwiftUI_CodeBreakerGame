# Code Breaker

A four-peg SwiftUI code-breaking game. Choose a color for each peg using its menu, then submit your guess. Six colors are available, repeated colors are allowed, and you have ten attempts.

Feedback is grouped, not positional: filled markers mean correct color and position, outlined markers mean a correct color in another position, and faint markers mean unmatched. Each secret peg can contribute to only one match. The secret is revealed when the game ends. New Game resets the board at any time.

The board uses flexible columns and a vertically scrolling history. Peg initials and accessibility labels supplement color, and feedback has an accessible count summary.

## Development

Open `CodeBreaker.xcodeproj` in Xcode 26 or later, choose the CodeBreaker scheme and an iOS 26 simulator, then Run. The existing project also targets macOS 15.6 and visionOS 26.

Run Product > Test (Command-U) for the XCTest suite. Scoring coverage includes exact and misplaced matches, duplicate colors, invalid lengths, and exhaustive comparisons of 6,561 code/guess pairs against an independent frequency-count calculation. Game-state tests cover wins, losses, the last attempt, rejected post-game submissions, and resetting.

`CodeBreakerGame.swift` contains the rules without SwiftUI dependencies. `ContentView.swift` owns the UI state and peg controls. `MatchMarkers.swift` safely renders any number of feedback markers, including zero; its preview exercises counts zero through eight.

The implementation was authored on Windows without Swift or Xcode available; simulator rendering and XCTest execution still need verification in Xcode.
