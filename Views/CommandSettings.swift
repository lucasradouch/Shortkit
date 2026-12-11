//
//  CommandSettings.swift
//
//  Shortkit
//  Created by Lucas Radouch
//  lucasradouch.com
//

import SwiftUI

struct CommandSettings: View {
    @Environment(\.dismiss) private var dismiss
    let isNewCommand: Bool
    let onCommit: (CommandItem) -> Void
    @State private var draft: CommandItem

    init(command: CommandItem, isNewCommand: Bool = false, onCommit: @escaping (CommandItem) -> Void) {
        self.isNewCommand = isNewCommand
        self.onCommit = onCommit
        _draft = State(initialValue: command)
    }

    private var canCommit: Bool {
        !draft.name.trimmingCharacters(in: .whitespaces).isEmpty
            && !draft.command.trimmingCharacters(in: .whitespaces).isEmpty
    }

    var body: some View {
        VStack(spacing: 20) {
            Text(isNewCommand ? "New Command" : "Edit Command")
                .font(.headline)

            VStack(alignment: .leading, spacing: 8) {
                Text("Name")
                    .font(.callout)
                TextField("Command Name", text: $draft.name)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("Command")
                    .font(.callout)
                TextField("Shell Command", text: $draft.command)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
            }

            HStack(spacing: 15) {
                Button("Cancel") {
                    dismiss()
                }

                Button(isNewCommand ? "Add" : "Save") {
                    onCommit(draft)
                    dismiss()
                }
                .keyboardShortcut(.return, modifiers: [])
                .disabled(!canCommit)
            }
            .padding(.top)
        }
        .padding()
        .frame(width: 400)
    }
}
