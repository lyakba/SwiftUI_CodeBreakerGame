enum PegColor: String, CaseIterable {
    case red, orange, yellow, green, blue, purple
}

enum Match: Equatable { case exact, inexact, nomatch }

struct Guess: Identifiable {
    let id: Int
    let colors: [PegColor]
    let feedback: [Match]
}

struct CodeBreakerGame {
    enum Status: Equatable { case playing, won, lost }
    static let codeLength = 4
    static let maximumAttempts = 10
    private let secret: [PegColor]
    private(set) var guesses: [Guess] = []
    private(set) var status: Status = .playing

    init(secret: [PegColor]? = nil) {
        if let secret {
            precondition(secret.count == Self.codeLength)
            self.secret = secret
        } else {
            self.secret = (0..<Self.codeLength).map { _ in PegColor.allCases.randomElement()! }
        }
    }

    var revealedCode: [PegColor]? { status == .playing ? nil : secret }
    var remainingAttempts: Int { Self.maximumAttempts - guesses.count }

    // Exact matches consume pegs first. Remaining colors can each be counted only once.
    // Group results so feedback never identifies the positions of matching pegs.
    static func score(guess: [PegColor], secret: [PegColor]) -> [Match]? {
        guard guess.count == codeLength, secret.count == codeLength else { return nil }
        var exact = 0
        var remainingSecret: [PegColor] = []
        var remainingGuess: [PegColor] = []
        for (chosen, expected) in zip(guess, secret) {
            if chosen == expected {
                exact += 1
            } else {
                remainingSecret.append(expected)
                remainingGuess.append(chosen)
            }
        }
        var misplaced = 0
        for color in remainingGuess {
            if let index = remainingSecret.firstIndex(of: color) {
                misplaced += 1
                remainingSecret.remove(at: index)
            }
        }
        return Array(repeating: .exact, count: exact)
            + Array(repeating: .inexact, count: misplaced)
            + Array(repeating: .nomatch, count: codeLength - exact - misplaced)
    }

    @discardableResult
    mutating func submit(_ colors: [PegColor]) -> Bool {
        guard status == .playing, let feedback = Self.score(guess: colors, secret: secret) else {
            return false
        }
        guesses.append(Guess(id: guesses.count + 1, colors: colors, feedback: feedback))
        if feedback.allSatisfy({ $0 == .exact }) {
            status = .won
        } else if remainingAttempts == 0 {
            status = .lost
        }
        return true
    }
}
