import SwiftUI

struct ContentView: View {
    @Environment(HabitStore.self) private var store
    @Environment(\.scenePhase) private var scenePhase
    @State private var today = Date()
    @State private var isAdding = false

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.background.ignoresSafeArea()
                if store.habits.isEmpty {
                    emptyState
                } else {
                    habitList
                }
            }
            .navigationTitle("Today")
            .toolbar {
                Button("Add Habit", systemImage: "plus") { isAdding = true }
            }
            .sheet(isPresented: $isAdding) { AddHabitView() }
        }
        .onChange(of: scenePhase) { today = Date() }
        .onReceive(NotificationCenter.default.publisher(for: .NSCalendarDayChanged).receive(on: RunLoop.main)) { _ in
            today = Date()
        }
    }

    private var emptyState: some View {
        ContentUnavailableView {
            Label("No habits yet", systemImage: "flame")
        } description: {
            Text("Add one and start your first streak.")
        } actions: {
            Button("Add Habit") { isAdding = true }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
        }
    }

    private var habitList: some View {
        ScrollView {
            LazyVStack(spacing: 14) {
                ProgressCard(today: today)
                ForEach(store.habits) { habit in
                    HabitRow(habit: habit, today: today)
                }
            }
            .padding()
        }
    }
}
