import SwiftUI

struct WorkoutView: View {
    @EnvironmentObject var store: DataStore
    @State private var showAdd = false

    var body: some View {
        NavigationView {
            List {
                ForEach(store.workouts.reversed()) { workout in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(workout.exercise.name).font(.headline)
                        Text("\(workout.exercise.muscle) · \(workout.exercise.equipment)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        ForEach(workout.sets) { set in
                            Text("\(String(format: "%.1f", set.weight)) kg × \(set.reps) 次")
                                .font(.caption)
                        }
                        let volume = workout.sets.reduce(0) { $0 + $1.weight * Double($1.reps) }
                        Text("容量 \(String(format: "%.0f", volume)) kg")
                            .font(.caption2)
                            .foregroundColor(.blue)
                    }
                }
                .onDelete { indexSet in
                    let reversed = Array(store.workouts.reversed())
                    let ids = indexSet.map { reversed[$0].id }
                    store.workouts.removeAll { ids.contains($0.id) }
                    store.save()
                }
            }
            .navigationTitle("训练")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button { showAdd = true } label: { Image(systemName: "plus") }
                }
            }
            .sheet(isPresented: $showAdd) {
                AddWorkoutView().environmentObject(store)
            }
        }
        .navigationViewStyle(.stack)
    }
}

struct AddWorkoutView: View {
    @EnvironmentObject var store: DataStore
    @Environment(\.dismiss) var dismiss

    @State private var exercises: [Exercise] = []
    @State private var selectedExercise: Exercise?
    @State private var sets: [WorkoutSet] = [WorkoutSet(weight: 60, reps: 10)]

    var body: some View {
        NavigationView {
            Form {
                Section("动作") {
                    Picker("选择动作", selection: $selectedExercise) {
                        Text("请选择").tag(nil as Exercise?)
                        ForEach(exercises) { ex in
                            Text("\(ex.name) · \(ex.muscle)").tag(ex as Exercise?)
                        }
                    }
                }
                Section("组数") {
                    ForEach($sets) { $set in
                        HStack {
                            TextField("重量", value: $set.weight, format: .number)
                                .keyboardType(.decimalPad)
                            Text("kg")
                            TextField("次数", value: $set.reps, format: .number)
                                .keyboardType(.numberPad)
                            Text("次")
                        }
                    }
                    .onDelete { sets.remove(atOffsets: $0) }
                    Button("加一组") {
                        sets.append(WorkoutSet(weight: sets.last?.weight ?? 60,
                                               reps: sets.last?.reps ?? 10))
                    }
                }
                Section {
                    Button("保存训练") {
                        guard let ex = selectedExercise else { return }
                        let entry = WorkoutEntry(exercise: ex, sets: sets, date: Date())
                        store.workouts.append(entry)
                        store.save()
                        dismiss()
                    }
                    .disabled(selectedExercise == nil || sets.isEmpty)
                }
            }
            .navigationTitle("记录训练")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("取消") { dismiss() }
                }
            }
            .onAppear { loadExercises() }
        }
        .navigationViewStyle(.stack)
    }

    private func loadExercises() {
        guard exercises.isEmpty else { return }
        if let url = Bundle.main.url(forResource: "movements", withExtension: "json"),
           let data = try? Data(contentsOf: url),
           let decoded = try? JSONDecoder().decode([Exercise].self, from: data) {
            exercises = decoded
        }
    }
}