import SwiftUI

/// One unified sheet enum per screen — stacking multiple `.sheet(item:)` or
/// `.alert(...)` modifiers on the same view is a known SwiftUI bug (only the
/// last-declared one reliably fires). Route every sheet through this enum.
enum WinkSheetMode: Identifiable {
    case add
    case edit(InsideJoke)
    case paywall

    var id: String {
        switch self {
        case .add: return "add"
        case .edit(let j): return j.id.uuidString
        case .paywall: return "paywall"
        }
    }
}

struct JokeEditSheet: View {
    let mode: WinkSheetMode
    let onSave: (String, String, String) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var title: String
    @State private var story: String
    @State private var withWhom: String

    init(mode: WinkSheetMode, onSave: @escaping (String, String, String) -> Void) {
        self.mode = mode
        self.onSave = onSave
        if case .edit(let j) = mode {
            _title = State(initialValue: j.title)
            _story = State(initialValue: j.story)
            _withWhom = State(initialValue: j.withWhom)
        } else {
            _title = State(initialValue: "")
            _story = State(initialValue: "")
            _withWhom = State(initialValue: "")
        }
    }

    private var sheetTitle: String {
        if case .edit = mode { return "Edit Inside Joke" }
        return "New Inside Joke"
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("The Setup") {
                    TextField("Short title, e.g. \"The parking garage incident\"", text: $title)
                        .accessibilityIdentifier("jokeTitleField")
                }
                Section("The Story") {
                    TextField("What actually happened", text: $story, axis: .vertical)
                        .lineLimit(2...6)
                        .accessibilityIdentifier("jokeStoryField")
                }
                Section("With") {
                    TextField("Who was there (optional)", text: $withWhom)
                        .accessibilityIdentifier("jokeWithWhomField")
                }
            }
            .navigationTitle(sheetTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        onSave(title, story, withWhom)
                        dismiss()
                    }
                    .accessibilityIdentifier("jokeSaveButton")
                    .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ||
                              story.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
        .dismissKeyboardOnTap()
    }
}
