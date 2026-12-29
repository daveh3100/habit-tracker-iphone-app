import SwiftUI

@main
struct MyApp: App {
    @State private var store = HabitStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(store)
                .tint(Theme.accent)
        }
    }
}
