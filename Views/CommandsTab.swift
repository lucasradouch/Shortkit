//
//  CommandsTab.swift
//
//  Shortkit
//  Created by Lucas Radouch
//  lucasradouch.com
//

import SwiftUI

struct CommandsTab: View {
    @EnvironmentObject var commandStore: CommandStore
    @State private var showAlert = false
    @State private var commandToDelete: CommandItem?

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            // Command List
            List {
                // Header row
                HStack(spacing: 15) {
                    Image(systemName: "arrow.up.arrow.down")
                        .frame(width: 25, alignment: .leading)
                    Text("Name")
                        .frame(width: 200, alignment: .leading)
                    Text("Command")
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .font(.headline)

                // Command rows
                ForEach(commandStore.commandItems) { item in
                    HStack(spacing: 15) {
                        // Drag handle
                        Image(systemName: "line.3.horizontal")
                            .frame(width: 25, alignment: .leading)

                        // Editable name field
                        TextField("Name", text: Binding(
                            get: { item.name },
                            set: { newValue in
                                if let index = commandStore.commandItems.firstIndex(where: { $0.id == item.id }) {
                                    commandStore.commandItems[index].name = newValue
                                }
                            }
                        ))
                        .frame(width: 200)

                        // Editable command field
                        TextField("Command", text: Binding(
                            get: { item.command },
                            set: { newValue in
                                if let index = commandStore.commandItems.firstIndex(where: { $0.id == item.id }) {
                                    commandStore.commandItems[index].command = newValue
                                }
                            }
                        ))
                        .frame(maxWidth: .infinity)

                        // Delete button with confirmation
                        Image(systemName: "minus.circle.fill")
                            .foregroundColor(.red)
                            .onTapGesture {
                                commandToDelete = item
                                showAlert = true
                            }
                    }
                }
                .onMove(perform: moveCommand)
            }
            .alert(isPresented: $showAlert) {
                Alert(
                    title: Text("Delete Command"),
                    message: Text("Are you sure you want to delete this command?"),
                    primaryButton: .destructive(Text("Delete")) {
                        if let item = commandToDelete, let index = commandStore.commandItems.firstIndex(where: { $0.id == item.id }) {
                            commandStore.commandItems.remove(at: index)
                        }
                    },
                    secondaryButton: .cancel()
                )
            }
            .border(Color.gray.opacity(0.3))

            // Add Command Button
            HStack {
                Button(action: {
                    commandStore.commandItems.append(CommandItem())
                }) {
                    Image(systemName: "plus")
                }
                Spacer()
            }
        }
        .padding()
    }

    private func moveCommand(from source: IndexSet, to destination: Int) {
        commandStore.commandItems.move(fromOffsets: source, toOffset: destination)
    }
}

struct CommandsTab_Previews: PreviewProvider {
    static var previews: some View {
        CommandsTab().environmentObject(CommandStore())
    }
}
