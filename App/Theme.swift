import SwiftUI

enum Theme {
    static let amber = Color(red: 1.0, green: 0.62, blue: 0.11)
    static let accent = Color(red: 0.94, green: 0.27, blue: 0.18)

    static let flame = LinearGradient(colors: [amber, accent], startPoint: .top, endPoint: .bottom)

    static let background = LinearGradient(
        colors: [amber.opacity(0.18), Color(.systemGroupedBackground)],
        startPoint: .top,
        endPoint: .center
    )

    static let habitColors: [Color] = [accent, amber, .pink, .purple, .blue, .teal, .green]

    static let habitSymbols: [String] = [
        "figure.walk", "book.fill", "drop.fill", "bed.double.fill", "dumbbell.fill",
        "leaf.fill", "pencil", "fork.knife", "music.note", "heart.fill"
    ]

    static func color(_ index: Int) -> Color {
        habitColors[index % habitColors.count]
    }
}

extension View {
    func card() -> some View {
        padding(16)
            .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 20))
    }
}
