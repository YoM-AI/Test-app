import SwiftUI

struct ContentView: View {
    @StateObject private var store = TodoStore()
    @State private var newTaskTitle = ""
    @State private var showingAddField = false
    @FocusState private var isTextFieldFocused: Bool

    var pendingItems: [TodoItem] {
        store.items.filter { !$0.isCompleted }
    }

    var completedItems: [TodoItem] {
        store.items.filter { $0.isCompleted }
    }

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                List {
                    if !pendingItems.isEmpty {
                        Section("未完了 (\(pendingItems.count))") {
                            ForEach(pendingItems) { item in
                                TodoRow(item: item) {
                                    store.toggleCompleted(item)
                                }
                            }
                            .onDelete { offsets in
                                let ids = offsets.map { pendingItems[$0].id }
                                store.items.removeAll { ids.contains($0.id) }
                            }
                        }
                    }

                    if !completedItems.isEmpty {
                        Section("完了済み (\(completedItems.count))") {
                            ForEach(completedItems) { item in
                                TodoRow(item: item) {
                                    store.toggleCompleted(item)
                                }
                            }
                            .onDelete { offsets in
                                let ids = offsets.map { completedItems[$0].id }
                                store.items.removeAll { ids.contains($0.id) }
                            }
                        }
                    }

                    if store.items.isEmpty {
                        ContentUnavailableView(
                            "タスクがありません",
                            systemImage: "checklist",
                            description: Text("右下の＋ボタンでタスクを追加しましょう")
                        )
                        .listRowBackground(Color.clear)
                    }
                }
                .listStyle(.insetGrouped)
                .navigationTitle("ToDoリスト")
                .toolbar {
                    if !completedItems.isEmpty {
                        ToolbarItem(placement: .navigationBarTrailing) {
                            Button("完了済みを削除") {
                                store.items.removeAll { $0.isCompleted }
                            }
                            .foregroundColor(.red)
                        }
                    }
                }

                // Add task button
                VStack(spacing: 0) {
                    if showingAddField {
                        HStack(spacing: 12) {
                            TextField("新しいタスクを入力...", text: $newTaskTitle)
                                .textFieldStyle(.plain)
                                .focused($isTextFieldFocused)
                                .onSubmit { addTask() }
                                .padding(.horizontal, 16)
                                .padding(.vertical, 14)
                                .background(Color(.systemBackground))
                                .cornerRadius(12)
                                .shadow(color: .black.opacity(0.1), radius: 4, y: 2)

                            Button(action: addTask) {
                                Image(systemName: "arrow.up.circle.fill")
                                    .font(.system(size: 36))
                                    .foregroundColor(newTaskTitle.trimmingCharacters(in: .whitespaces).isEmpty ? .gray : .blue)
                            }
                            .disabled(newTaskTitle.trimmingCharacters(in: .whitespaces).isEmpty)
                        }
                        .padding(.horizontal, 20)
                        .padding(.bottom, 16)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                    }
                }
                .animation(.spring(response: 0.3), value: showingAddField)

                // Floating add button
                HStack {
                    Spacer()
                    Button(action: toggleAddField) {
                        Image(systemName: showingAddField ? "xmark" : "plus")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(width: 56, height: 56)
                            .background(showingAddField ? Color.gray : Color.blue)
                            .clipShape(Circle())
                            .shadow(color: .black.opacity(0.2), radius: 8, y: 4)
                            .rotationEffect(.degrees(showingAddField ? 0 : 0))
                    }
                    .padding(.trailing, 24)
                    .padding(.bottom, showingAddField ? 88 : 24)
                    .animation(.spring(response: 0.3), value: showingAddField)
                }
            }
        }
    }

    private func toggleAddField() {
        withAnimation {
            showingAddField.toggle()
            if showingAddField {
                isTextFieldFocused = true
            } else {
                newTaskTitle = ""
                isTextFieldFocused = false
            }
        }
    }

    private func addTask() {
        let trimmed = newTaskTitle.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }
        store.add(title: trimmed)
        newTaskTitle = ""
        isTextFieldFocused = true
    }
}

struct TodoRow: View {
    let item: TodoItem
    let onToggle: () -> Void

    var body: some View {
        HStack(spacing: 14) {
            Button(action: onToggle) {
                Image(systemName: item.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 24))
                    .foregroundColor(item.isCompleted ? .green : .gray)
                    .animation(.spring(response: 0.2), value: item.isCompleted)
            }
            .buttonStyle(.plain)

            Text(item.title)
                .font(.body)
                .foregroundColor(item.isCompleted ? .secondary : .primary)
                .strikethrough(item.isCompleted, color: .secondary)
                .animation(.easeInOut(duration: 0.2), value: item.isCompleted)

            Spacer()
        }
        .padding(.vertical, 4)
        .contentShape(Rectangle())
    }
}

#Preview {
    ContentView()
}
