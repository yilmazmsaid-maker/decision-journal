import SwiftUI

/// Form for creating a new decision.
struct NewDecisionView: View {
    @StateObject private var viewModel = NewDecisionViewModel()
    @Environment(\.dismiss) private var dismiss
    @State private var showDiscardAlert = false

    var onSave: (() -> Void)?

    var body: some View {
        NavigationStack {
            Form {
                // Section 1: The Basics
                Section {
                    TextField("What's the decision?", text: $viewModel.title)
                        .textInputAutocapitalization(.sentences)
                    if let error = viewModel.titleError {
                        Text(error).font(.caption).foregroundStyle(.red)
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Category")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        CategoryPicker(selection: $viewModel.category)
                    }
                } header: {
                    Text("The Basics")
                }

                // Section 2: Context
                Section {
                    TextField(
                        "What's the situation? What led to this decision?",
                        text: $viewModel.context,
                        axis: .vertical
                    )
                    .lineLimit(3...6)

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Options Considered")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)

                        ForEach(viewModel.optionsConsidered.indices, id: \.self) { index in
                            HStack {
                                TextField(
                                    "Option \(index + 1)",
                                    text: $viewModel.optionsConsidered[index]
                                )

                                if viewModel.optionsConsidered.count > 1 {
                                    Button {
                                        viewModel.removeOption(at: index)
                                    } label: {
                                        Image(systemName: "minus.circle.fill")
                                            .foregroundStyle(.red)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }

                        Button {
                            viewModel.addOption()
                        } label: {
                            Label("Add option", systemImage: "plus.circle")
                                .font(.subheadline)
                        }
                    }

                    TextField("What did you decide?", text: $viewModel.chosenOption)
                        .textInputAutocapitalization(.sentences)
                    if let error = viewModel.chosenOptionError {
                        Text(error).font(.caption).foregroundStyle(.red)
                    }
                } header: {
                    Text("Context")
                }

                // Section 3: Your Thinking
                Section {
                    TextField(
                        "Why did you make this choice?",
                        text: $viewModel.reasoning,
                        axis: .vertical
                    )
                    .lineLimit(3...6)

                    ConfidenceSlider(
                        label: "Confidence Level",
                        value: $viewModel.confidenceLevel
                    )

                    TextField(
                        "What do you expect to happen?",
                        text: $viewModel.expectedOutcome,
                        axis: .vertical
                    )
                    .lineLimit(2...4)
                    if let error = viewModel.expectedOutcomeError {
                        Text(error).font(.caption).foregroundStyle(.red)
                    }
                } header: {
                    Text("Your Thinking")
                }

                // Section 4: Follow-up
                Section {
                    DateQuickSelect(selectedDate: $viewModel.reviewDate)
                    if let error = viewModel.reviewDateError {
                        Text(error).font(.caption).foregroundStyle(.red)
                    }
                } header: {
                    Text("Follow-up")
                } footer: {
                    Text("You'll be reminded to review this decision on the selected date.")
                }
            }
            .navigationTitle("New Decision")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        if viewModel.hasUnsavedData {
                            showDiscardAlert = true
                        } else {
                            dismiss()
                        }
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        if viewModel.save() != nil {
                            onSave?()
                            dismiss()
                        }
                    }
                    .fontWeight(.semibold)
                }
            }
            .alert("Discard Changes?", isPresented: $showDiscardAlert) {
                Button("Discard", role: .destructive) { dismiss() }
                Button("Keep Editing", role: .cancel) {}
            } message: {
                Text("You have unsaved changes. Are you sure you want to discard them?")
            }
        }
    }
}

#Preview {
    NewDecisionView()
}
