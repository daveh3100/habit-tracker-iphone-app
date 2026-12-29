import SwiftUI

struct ProgressCard: View {
    @Environment(HabitStore.self) private var store
    let today: Date

    private var done: Int {
        store.habits.filter { $0.isDone(on: today) }.count
    }

    private var progress: Double {
        Double(done) / Double(max(store.habits.count, 1))
    }

    var body: some View {
        HStack(spacing: 20) {
            ZStack {
                Circle().stroke(Theme.amber.opacity(0.2), lineWidth: 10)
                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(Theme.flame, style: StrokeStyle(lineWidth: 10, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                Image(systemName: "flame.fill")
                    .font(.title)
                    .foregroundStyle(Theme.flame)
            }
            .frame(width: 80, height: 80)

            VStack(alignment: .leading, spacing: 4) {
                Text("\(done) of \(store.habits.count) done")
                    .font(.system(.title2, design: .rounded, weight: .bold))
                Text(today, format: .dateTime.weekday(.wide).month().day())
                    .foregroundStyle(.secondary)
            }
            Spacer()
        }
        .card()
        .animation(.spring, value: progress)
    }
}

struct HabitRow: View {
    @Environment(HabitStore.self) private var store
    let habit: Habit
    let today: Date

    private var isDone: Bool { habit.isDone(on: today) }
    private var color: Color { Theme.color(habit.colorIndex) }

    var body: some View {
        Button {
            withAnimation(.spring) { store.toggle(habit, on: today) }
        } label: {
            VStack(spacing: 14) {
                header
                WeekDots(habit: habit, today: today)
            }
            .card()
        }
        .buttonStyle(.plain)
        .sensoryFeedback(.success, trigger: isDone)
        .contextMenu {
            Button("Delete Habit", systemImage: "trash", role: .destructive) {
                withAnimation(.spring) { store.delete(habit) }
            }
        }
        .accessibilityValue(isDone ? "Done" : "Not done")
    }

    private var header: some View {
        HStack(spacing: 14) {
            Image(systemName: habit.symbol)
                .font(.title3)
                .foregroundStyle(color)
                .frame(width: 44, height: 44)
                .background(color.opacity(0.15), in: Circle())

            VStack(alignment: .leading, spacing: 2) {
                Text(habit.name)
                    .font(.system(.headline, design: .rounded))
                Label("\(habit.streak(asOf: today)) day streak", systemImage: "flame.fill")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer()

            Image(systemName: isDone ? "checkmark.circle.fill" : "circle")
                .font(.system(size: 34))
                .foregroundStyle(color)
                .contentTransition(.symbolEffect(.replace))
        }
    }
}

struct WeekDots: View {
    let habit: Habit
    let today: Date

    private var days: [Date] {
        (0..<7).reversed().compactMap { offset -> Date? in
            Calendar.current.date(byAdding: .day, value: -offset, to: today)
        }
    }

    var body: some View {
        HStack {
            ForEach(days, id: \.self) { day in
                VStack(spacing: 6) {
                    Text(day, format: .dateTime.weekday(.narrow))
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                    Circle()
                        .fill(habit.isDone(on: day) ? Theme.color(habit.colorIndex) : Color.secondary.opacity(0.2))
                        .frame(width: 14, height: 14)
                }
                .frame(maxWidth: .infinity)
            }
        }
    }
}
