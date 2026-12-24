import SwiftUI

struct ContentView: View {
    @EnvironmentObject var store: DataStore

    var body: some View {
        TabView {
            DietView()
                .tabItem { Label("饮食", systemImage: "fork.knife") }
            WorkoutView()
                .tabItem { Label("训练", systemImage: "dumbbell") }
            WeightView()
                .tabItem { Label("体重", systemImage: "scalemass") }
            AdviceView()
                .tabItem { Label("建议", systemImage: "lightbulb") }
        }
    }
}