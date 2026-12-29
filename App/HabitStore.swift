import Foundation
import Observation

struct Habit: Identifiable, Codable {
    var id = UUID()
    var name: String
    var symbol: String
    var colorIndex: Int
    var completedDays: Set<String> = []

    static func key(for date: Date) -> String {
        let parts = Calendar.current.dateComponents([.year, .month, .day], from: date)
        return "\(parts.year ?? 0)-\(parts.month ?? 0)-\(parts.day ?? 0)"
    }

    func isDone(on date: Date) -> Bool {
        completedDays.contains(Habit.key(for: date))
    }

    // An unchecked today does not break the streak until the day is over.
    func streak(asOf today: Date) -> Int {
        let calendar = Calendar.current
        var day = today
        if !isDone(on: day) {
            day = calendar.date(byAdding: .day, value: -1, to: day) ?? day
        }
        var count = 0
        while isDone(on: day) {
            count += 1
            guard let previous = calendar.date(byAdding: .day, value: -1, to: day) else { break }
            day = previous
        }
        return count
    }
}

@Observable
final class HabitStore {
    private(set) var habits: [Habit] = []
    private let storageKey = "habits"

    init() {
        guard let data = UserDefaults.standard.data(forKey: storageKey),
              let saved = try? JSONDecoder().decode([Habit].self, from: data) else { return }
        habits = saved
    }

    func add(name: String, symbol: String, colorIndex: Int) {
        habits.append(Habit(name: name, symbol: symbol, colorIndex: colorIndex))
        save()
    }

    func toggle(_ habit: Habit, on date: Date) {
        guard let index = habits.firstIndex(where: { $0.id == habit.id }) else { return }
        let key = Habit.key(for: date)
        if habits[index].completedDays.contains(key) {
            habits[index].completedDays.remove(key)
        } else {
            habits[index].completedDays.insert(key)
        }
        save()
    }

    func delete(_ habit: Habit) {
        habits.removeAll { $0.id == habit.id }
        save()
    }

    private func save() {
        if let data = try? JSONEncoder().encode(habits) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
    }
}
