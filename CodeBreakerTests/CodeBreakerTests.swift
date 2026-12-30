import XCTest
@testable import CodeBreaker

@MainActor
final class CodeBreakerTests: XCTestCase {
    func testScoringExamples() {
        let secret: [PegColor] = [.red, .red, .blue, .green]
        let cases: [([PegColor], [Match])] = [
            (secret, [.exact, .exact, .exact, .exact]),
            ([.yellow, .purple, .orange, .yellow], [.nomatch, .nomatch, .nomatch, .nomatch]),
            ([.green, .blue, .red, .red], [.inexact, .inexact, .inexact, .inexact]),
            ([.red, .red, .red, .red], [.exact, .exact, .nomatch, .nomatch]),
            ([.red, .blue, .red, .red], [.exact, .inexact, .inexact, .nomatch]),
            ([.blue, .blue, .blue, .blue], [.exact, .nomatch, .nomatch, .nomatch])
        ]
        for (guess, expected) in cases {
            XCTAssertEqual(CodeBreakerGame.score(guess: guess, secret: secret), expected)
        }
    }

    func testScoringAgainstIndependentFrequencyCounts() throws {
        // All 6,561 pairs over three colors exercise repeated colors and permutations.
        let palette: [PegColor] = [.red, .blue, .green]
        let codes = (0..<81).map { value in
            (0..<4).map { position in
                palette[(value / [1, 3, 9, 27][position]) % 3]
            }
        }
        for secret in codes {
            for guess in codes {
                let result = try XCTUnwrap(CodeBreakerGame.score(guess: guess, secret: secret))
                let exact = zip(guess, secret).filter { $0.0 == $0.1 }.count
                let totalMatches = palette.reduce(0) { total, color in
                    total + min(guess.filter { $0 == color }.count, secret.filter { $0 == color }.count)
                }
                XCTAssertEqual(result.count, 4)
                XCTAssertEqual(result.filter { $0 == .exact }.count, exact)
                XCTAssertEqual(result.filter { $0 == .inexact }.count, totalMatches - exact)
                XCTAssertEqual(result.filter { $0 == .nomatch }.count, 4 - totalMatches)
            }
        }
    }

    func testInvalidLengthsAreRejectedWithoutConsumingAttempts() {
        var game = CodeBreakerGame(secret: [.red, .red, .red, .red])
        for count in [0, 1, 3, 5, 8] {
            let invalid = Array(repeating: PegColor.red, count: count)
            XCTAssertNil(CodeBreakerGame.score(guess: invalid, secret: [.red, .red, .red, .red]))
            XCTAssertNil(CodeBreakerGame.score(guess: [.red, .red, .red, .red], secret: invalid))
            XCTAssertFalse(game.submit(invalid))
        }
        XCTAssertTrue(game.guesses.isEmpty)
        XCTAssertEqual(game.remainingAttempts, 10)
        XCTAssertEqual(game.status, .playing)
        XCTAssertNil(game.revealedCode)
    }

    func testWinRecordsGuessAndBlocksFurtherSubmissions() {
        let secret: [PegColor] = [.red, .blue, .green, .yellow]
        var game = CodeBreakerGame(secret: secret)
        XCTAssertTrue(game.submit(secret))
        XCTAssertEqual(game.status, .won)
        XCTAssertEqual(game.revealedCode, secret)
        XCTAssertEqual(game.guesses.first?.colors, secret)
        XCTAssertEqual(game.guesses.first?.id, 1)
        XCTAssertFalse(game.submit(secret))
        XCTAssertEqual(game.guesses.count, 1)
    }

    func testLossAndRestart() {
        let secret = Array(repeating: PegColor.red, count: 4)
        var game = CodeBreakerGame(secret: secret)
        for attempt in 1...10 {
            XCTAssertTrue(game.submit(Array(repeating: .blue, count: 4)))
            XCTAssertEqual(game.guesses.last?.id, attempt)
            XCTAssertEqual(game.status, attempt == 10 ? .lost : .playing)
        }
        XCTAssertEqual(game.remainingAttempts, 0)
        XCTAssertEqual(game.revealedCode, secret)
        XCTAssertFalse(game.submit(secret))
        game = CodeBreakerGame(secret: secret)
        XCTAssertEqual(game.status, .playing)
        XCTAssertTrue(game.guesses.isEmpty)
        XCTAssertNil(game.revealedCode)
        XCTAssertEqual(game.remainingAttempts, 10)
    }

    func testCorrectFinalAttemptWinsInsteadOfLosing() {
        let secret = Array(repeating: PegColor.red, count: 4)
        var game = CodeBreakerGame(secret: secret)
        for _ in 0..<9 { game.submit(Array(repeating: .blue, count: 4)) }
        XCTAssertTrue(game.submit(secret))
        XCTAssertEqual(game.status, .won)
        XCTAssertEqual(game.remainingAttempts, 0)
    }
}
