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
        VStack(alignment: .leading, spacing: 16) {
            if commandStore.logEntries.isEmpty {
                Text("No entries yet.")
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                List {
                    ForEach(parseLogEntries(), id: \.self) { entry in
                        HStack(alignment: .firstTextBaseline, spacing: 12) {
                            Text(entry.time)
                                .frame(width: 148, alignment: .leading)
                                .lineLimit(1)
                                .foregroundColor(.secondary)
                            Text(entry.command)
                                .frame(width: 120, alignment: .leading)
                                .lineLimit(1)
                            Text(entry.action)
                                .frame(width: 64, alignment: .leading)
                                .foregroundColor(entry.action == "Success" ? .green : .red)
                                .lineLimit(1)
                            Text(entry.error == "None" || entry.error == "No error" ? "" : entry.error)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .lineLimit(1)
                                .truncationMode(.tail)
                                .foregroundColor(.secondary)
                        }
                        .padding(.vertical, 2)
                    }
                }
            }

            HStack {
                Button("Clear") {
                    commandStore.clearLog()
                }
                .disabled(commandStore.logEntries.isEmpty)
                Spacer()
            }
        }
        .padding(20)
    }
    
    private func parseLogEntries() -> [LogEntry] {
        return commandStore.logEntries.map { logEntry in
            parseLogEntry(logEntry)
        }
    }
    
    private func parseLogEntry(_ logEntry: String) -> LogEntry {
        let components = logEntry.components(separatedBy: " - ")
        guard components.count == 2 else {
            return LogEntry(command: "Unknown", action: "Unknown", time: "Unknown", error: "Invalid log entry")
        }
        
        let timeComponent = formatTime(components[0])
        let remainingText = components[1]
        
        if remainingText.starts(with: "Successfully") {
            let commandName = remainingText.replacingOccurrences(of: "Successfully executed: ", with: "")
            return LogEntry(command: commandName, action: "Success", time: timeComponent, error: "No error")
        } else {
            let errorComponents = remainingText.components(separatedBy: ": ")
            let commandName = errorComponents.count > 1 ? errorComponents[1] : "Unknown"
            let errorMessage = errorComponents.count > 2 ? errorComponents[2] : errorComponents[0]
            return LogEntry(command: commandName, action: "Failed", time: timeComponent, error: errorMessage)
        }
    }
    
    private func formatTime(_ timeString: String) -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "MM/dd/yy HH:mm:ss"
        
        if let date = dateFormatter.date(from: timeString) {
            dateFormatter.dateFormat = "MM/dd/yy    hh:mm:ss a"
            return dateFormatter.string(from: date)
        }
        return timeString
    }
}

struct LogTab_Previews: PreviewProvider {
    static var previews: some View {
        LogTab().environmentObject(CommandStore())
    }
}
