import SwiftUI

struct MatchMarkers: View {
    let matches: [Match]

    var body: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 12, maximum: 12))], spacing: 4) {
            ForEach(matches.indices, id: \.self) { index in
                Circle()
                    .fill(matches[index] == .exact ? Color.primary : Color.clear)
                    .overlay {
                        Circle().strokeBorder(
                            matches[index] == .nomatch ? Color.secondary.opacity(0.3) : Color.primary,
                            lineWidth: 1
                        )
                    }
                    .frame(width: 12, height: 12)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(matches.filter { $0 == .exact }.count) exact, \(matches.filter { $0 == .inexact }.count) misplaced, \(matches.filter { $0 == .nomatch }.count) unmatched")
    }
}

#Preview {
    VStack {
        ForEach(0..<9) { count in
            MatchMarkers(matches: Array(repeating: .exact, count: count))
        }
    }
    .frame(width: 60)
}
