//
//  LogTab.swift
//
//  Shortkit
//  Created by Lucas Radouch
//  lucasradouch.com
//

import SwiftUI

struct LogEntry: Identifiable, Hashable {
    let id = UUID()
    let command: String
    let action: String
    let time: String
    let error: String
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
    
    static func == (lhs: LogEntry, rhs: LogEntry) -> Bool {
        lhs.id == rhs.id
    }
}

struct LogTab: View {
    @EnvironmentObject var commandStore: CommandStore
    
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            List {
                ForEach(parseLogEntries(), id: \.self) { entry in
                    HStack {
                        Text(entry.time)
                            .frame(width: 140, alignment: .leading)
                            .lineLimit(1)
                            .truncationMode(.middle)
                        Text(entry.command)
                            .frame(width: 120, alignment: .leading)
                            .lineLimit(1)
                            .truncationMode(.tail)
                        Text(entry.action)
                            .frame(width: 80, alignment: .leading)
                            .foregroundColor(entry.action == "Success" ? .green : .red)
                            .lineLimit(1)
                        Text(entry.error == "None" ? "No error" : entry.error)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .lineLimit(1)
                            .truncationMode(.tail)
                    }
                    .padding(.vertical, 2)
                }
            }
            .border(Color.gray.opacity(0.3))
            
            HStack {
                Button("Clear") {
                    commandStore.clearLog()
                }
            }
        }
        .padding()
    }
    
    private func parseLogEntries() -> [LogEntry] {
        return commandStore.logEntries.map { logString in
            let components = logString.components(separatedBy: " - ")
            let timeComponent = components.first ?? ""
            let remainingText = components.dropFirst().joined(separator: " - ")
            
            if remainingText.contains("Successfully executed") {
                let commandName = remainingText.replacingOccurrences(of: "Successfully executed: ", with: "")
                return LogEntry(command: commandName, action: "Success", time: timeComponent, error: "No error")
            } else {
                let errorComponents = remainingText.components(separatedBy: ": ")
                let commandName = errorComponents.count > 1 ? errorComponents[1] : "Unknown"
                let errorMessage = errorComponents.count > 2 ? errorComponents[2] : errorComponents[0]
                return LogEntry(command: commandName, action: "Failed", time: timeComponent, error: errorMessage)
            }
        }
    }
}

struct LogTab_Previews: PreviewProvider {
    static var previews: some View {
        LogTab().environmentObject(CommandStore())
    }
}
