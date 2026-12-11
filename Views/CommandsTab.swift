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
    @State private var showingCommandSettings = false
    @State private var editingCommand: CommandItem?
    
    private func moveCommand(from source: IndexSet, to destination: Int) {
        commandStore.commandItems.move(fromOffsets: source, toOffset: destination)
        NotificationCenter.default.post(name: Notification.Name("CommandsUpdated"), object: nil)
    }
    
    private func startEditing(_ item: CommandItem) {
        editingCommand = item
        showingCommandSettings = true
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            if commandStore.commandItems.isEmpty {
                Text("No commands yet.")
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
            List {
                ForEach(commandStore.commandItems) { item in
                    HStack(spacing: 12) {
                        let light = commandStore.light(for: item)
                        Circle()
                            .fill(light.color)
                            .frame(width: 8, height: 8)
                            .help(light.help)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(item.name)
                                .lineLimit(1)
                            Text(item.command)
                                .font(.callout)
                                .foregroundColor(.secondary)
                                .lineLimit(1)
                        }

                        Spacer(minLength: 8)

                        Button {
                            startEditing(item)
                        } label: {
                            Image(systemName: "gearshape")
                        }
                        .buttonStyle(PlainButtonStyle())
                        .help("Edit command")

                        Button {
                            commandToDelete = item
                            showAlert = true
                        } label: {
                            Image(systemName: "minus.circle.fill")
                                .foregroundColor(.red)
                        }
                        .buttonStyle(PlainButtonStyle())
                        .help("Delete command")
                    }
                    .padding(.vertical, 2)
                }
                .onMove(perform: moveCommand)
            }
            }
            HStack {
                Button(action: {
                    editingCommand = nil
                    showingCommandSettings = true
                }) {
                    Image(systemName: "plus")
                }
                .help("Add command")
                Spacer()
            }
        }
        .padding(20)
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
        .sheet(isPresented: $showingCommandSettings) {
            if let editingCommand = editingCommand,
               let index = commandStore.commandItems.firstIndex(where: { $0.id == editingCommand.id }) {
                CommandSettings(command: commandStore.commandItems[index]) { updated in
                    if commandStore.commandItems.indices.contains(index) {
                        commandStore.commandItems[index] = updated
                    }
                }
            } else if editingCommand == nil {
                CommandSettings(command: CommandItem(), isNewCommand: true) { newCommand in
                    commandStore.commandItems.append(newCommand)
                }
            }
        }
        .onChange(of: showingCommandSettings) { isShowing in
            if !isShowing {
                editingCommand = nil
            }
        }
    }
}

struct CommandsTab_Previews: PreviewProvider {
    static var previews: some View {
        CommandsTab().environmentObject(CommandStore())
    }
}
