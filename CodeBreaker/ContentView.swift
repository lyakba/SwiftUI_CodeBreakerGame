import SwiftUI

struct ContentView: View {
    @State private var game = CodeBreakerGame()
    @State private var selection: [PegColor?] = Array(repeating: nil, count: 4)

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    Text("Code Breaker").font(.largeTitle.bold())
                    Text("Find the four-color code in ten guesses. Colors can repeat.")
                        .foregroundStyle(.secondary)
                    Text("Filled = exact. Outline = misplaced. Faint = unmatched. Feedback does not show positions.")
                        .font(.callout)

                    ForEach(game.guesses) { guess in
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Guess \(guess.id)").font(.headline)
                            GuessRow(colors: guess.colors)
                            MatchMarkers(matches: guess.feedback).frame(width: 60)
                        }
                        .padding()
                        .background(.quaternary, in: RoundedRectangle(cornerRadius: 16))
                    }

                    VStack(alignment: .leading, spacing: 16) {
                        if game.status == .playing {
                            Text("\(game.remainingAttempts) attempts remaining").font(.headline)
                            Text("Tap each peg to choose or change its color.").font(.callout)
                            LazyVGrid(columns: pegColumns, spacing: 8) {
                                ForEach(selection.indices, id: \.self) { index in
                                    Menu {
                                        ForEach(PegColor.allCases, id: \.self) { color in
                                            Button(color.rawValue.capitalized) { selection[index] = color }
                                        }
                                    } label: {
                                        PegView(color: selection[index], placeholder: "\(index + 1)")
                                    }
                                    .accessibilityLabel("Peg \(index + 1), \(selection[index]?.rawValue ?? "empty")")
                                    .accessibilityHint("Choose a color")
                                }
                            }
                            Button("Submit Guess") {
                                if game.submit(selection.compactMap { $0 }) {
                                    selection = Array(repeating: nil, count: 4)
                                }
                            }
                            .buttonStyle(.borderedProminent)
                            .disabled(selection.contains { $0 == nil })
                        } else {
                            Text(game.status == .won ? "You cracked the code!" : "No attempts left")
                                .font(.title2.bold())
                            Text("The code was:")
                            if let code = game.revealedCode { GuessRow(colors: code) }
                        }

                        Button("New Game") {
                            game = CodeBreakerGame()
                            selection = Array(repeating: nil, count: 4)
                        }
                        .buttonStyle(.bordered)
                    }
                    .id("controls")
                }
                .padding()
                .frame(maxWidth: 520, alignment: .leading)
                .frame(maxWidth: .infinity)
            }
            .onChange(of: game.guesses.count) {
                withAnimation { proxy.scrollTo("controls", anchor: .bottom) }
            }
        }
    }
}

private let pegColumns = Array(repeating: GridItem(.flexible(), spacing: 8), count: 4)

private struct GuessRow: View {
    let colors: [PegColor]
    var body: some View {
        LazyVGrid(columns: pegColumns, spacing: 8) {
            ForEach(colors.indices, id: \.self) { index in
                PegView(color: colors[index])
            }
        }
    }
}

private struct PegView: View {
    let color: PegColor?
    var placeholder = "?"

    var body: some View {
        Circle()
            .fill(color?.displayColor ?? Color.secondary.opacity(0.1))
            .overlay { Circle().strokeBorder(.primary.opacity(0.3)) }
            .overlay {
                Text(color.map { String($0.rawValue.prefix(1)).uppercased() } ?? placeholder)
                    .font(.headline)
                    .foregroundStyle(color == nil ? Color.primary : (color == .blue || color == .purple ? Color.white : Color.black))
            }
            .frame(maxWidth: 52)
            .aspectRatio(1, contentMode: .fit)
            .frame(maxWidth: .infinity, minHeight: 44)
            .accessibilityLabel(color?.rawValue ?? "Empty peg")
    }
}

private extension PegColor {
    var displayColor: Color {
        switch self {
        case .red: .red
        case .orange: .orange
        case .yellow: .yellow
        case .green: .green
        case .blue: .blue
        case .purple: .purple
        }
    }
}

#Preview { ContentView() }
