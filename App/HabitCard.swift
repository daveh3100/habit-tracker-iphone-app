import SwiftUI

struct HabitCard: View {
    let habit: Habit
    let today: Date
    let onToggle: () -> Void

    private var tint: Color { Theme.tint(habit.tintIndex) }
    private var isDone: Bool { habit.isDone(on: today) }
    private var streak: Int { habit.streak(asOf: today) }

    var body: some View {
        Button(action: onToggle) {
            VStack(spacing: 16) {
                topRow
                WeekStrip(habit: habit, today: today, tint: tint)
            }
            .padding(18)
            .background(Theme.card, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
            .contentShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            .shadow(color: .black.opacity(0.05), radius: 10, y: 4)
        }
        .buttonStyle(CardButtonStyle())
        .sensoryFeedback(.success, trigger: isDone) { (_: Bool, new: Bool) -> Bool in new }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(habit.name)
        .accessibilityValue("\(isDone ? "Done today" : "Not done today"), \(streak) day streak")
        .accessibilityAddTraits(.isButton)
        .accessibilityAction { onToggle() }
    }

    private var topRow: some View {
        HStack(spacing: 14) {
            Image(systemName: habit.symbol)
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(tint)
                .frame(width: 46, height: 46)
                .background(tint.opacity(0.15), in: RoundedRectangle(cornerRadius: 14, style: .continuous))

            VStack(alignment: .leading, spacing: 4) {
                Text(habit.name)
                    .font(.system(.headline, design: .rounded))
                    .foregroundStyle(Color.primary)
                    .multilineTextAlignment(.leading)
                    .lineLimit(2)
                streakLabel
            }
            Spacer(minLength: 8)
            checkmark
        }
    }

    private var streakLabel: some View {
        HStack(spacing: 5) {
            Image(systemName: streak > 0 ? "flame.fill" : "flame")
                .foregroundStyle(streak > 0 ? Theme.ember : Color.secondary)
            Text(streak > 0 ? "\(streak) day streak" : "No streak yet")
                .foregroundStyle(Color.secondary)
                .contentTransition(.numericText())
        }
        .font(.system(.subheadline, design: .rounded).weight(.medium))
    }

    private var checkmark: some View {
        ZStack {
            Circle()
                .strokeBorder(Theme.track, lineWidth: 3)
            Circle()
                .fill(tint)
                .scaleEffect(isDone ? 1 : 0.01)
                .opacity(isDone ? 1 : 0)
            Image(systemName: "checkmark")
                .font(.system(size: 17, weight: .bold))
                .foregroundStyle(.white)
                .scaleEffect(isDone ? 1 : 0.3)
                .opacity(isDone ? 1 : 0)
        }
        .frame(width: 44, height: 44)
    }
}

struct WeekStrip: View {
    let habit: Habit
    let today: Date
    let tint: Color

    var body: some View {
        HStack(spacing: 0) {
            ForEach(Day.lastSeven(endingAt: today), id: \.self) { (date: Date) in
                dayColumn(date)
            }
        }
    }

    private func dayColumn(_ date: Date) -> some View {
        let isToday: Bool = date == today
        return VStack(spacing: 6) {
            Text(Day.letter(for: date))
                .font(.system(.caption2, design: .rounded).weight(isToday ? .bold : .medium))
                .foregroundStyle(isToday ? Color.primary : Color.secondary)
            Capsule()
                .fill(habit.isDone(on: date) ? tint : Theme.track)
                .frame(height: 8)
                .padding(.horizontal, 3)
        }
        .frame(maxWidth: .infinity)
    }
}
