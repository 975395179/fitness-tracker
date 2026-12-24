import SwiftUI

struct WeightView: View {
    @EnvironmentObject var store: DataStore
    @State private var input = ""
    @State private var showInput = false

    private var sorted: [WeightEntry] {
        store.weightEntries.sorted { $0.date < $1.date }
    }

    var body: some View {
        NavigationView {
            VStack {
                if sorted.count >= 2 {
                    WeightChart(entries: sorted)
                        .frame(height: 180)
                        .padding(.horizontal)
                }

                List(Array(sorted.reversed())) { entry in
                    HStack {
                        Text(entry.date, style: .date)
                        Spacer()
                        Text("\(String(format: "%.1f", entry.weight)) kg").bold()
                    }
                }
                .onDelete { indexSet in
                    let reversed = Array(sorted.reversed())
                    let ids = indexSet.map { reversed[$0].id }
                    store.weightEntries.removeAll { ids.contains($0.id) }
                    store.save()
                }
            }
            .navigationTitle("体重")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button { showInput = true } label: { Image(systemName: "plus") }
                }
            }
            .sheet(isPresented: $showInput) {
                NavigationView {
                    Form {
                        TextField("体重 (kg)", text: $input).keyboardType(.decimalPad)
                        Button("保存") {
                            if let v = Double(input), v > 0 {
                                store.weightEntries.append(WeightEntry(weight: v, date: Date()))
                                store.profile.weightKg = v
                                store.save()
                                input = ""
                                showInput = false
                            }
                        }
                    }
                    .navigationTitle("记录体重")
                }
            }
        }
        .navigationViewStyle(.stack)
    }
}

struct WeightChart: View {
    let entries: [WeightEntry]

    var body: some View {
        Canvas { context, size in
            guard entries.count >= 2 else { return }
            let values = entries.map(\.weight)
            let minV = values.min()! - 1
            let maxV = values.max()! + 1
            let range = max(maxV - minV, 0.1)

            var path = Path()
            for (i, entry) in entries.enumerated() {
                let x = CGFloat(i) / CGFloat(entries.count - 1) * size.width
                let y = size.height - CGFloat((entry.weight - minV) / range) * size.height
                if i == 0 { path.move(to: CGPoint(x: x, y: y)) }
                else { path.addLine(to: CGPoint(x: x, y: y)) }
            }
            context.stroke(path, with: .color(.blue), lineWidth: 2)
        }
    }
}