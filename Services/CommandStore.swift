//
//  CommandStore.swift
//
//  Shortkit
//  Created by Lucas Radouch
//  lucasradouch.com
//

import Foundation
import SwiftUI

class CommandStore: ObservableObject {
    // Commands managed in the app
    @Published var commandItems: [CommandItem] = {
        if let data = UserDefaults.standard.data(forKey: "commandItems"),
           let savedCommands = try? JSONDecoder().decode([CommandItem].self, from: data) {
            return savedCommands
        } else {
            return [CommandItem()]
        }
    }() {
        didSet {
            saveCommands()
        }
    }

    // Sound settings
    @Published var soundSettings: SoundSettings = {
        if let data = UserDefaults.standard.data(forKey: "soundSettings"),
           let savedSettings = try? JSONDecoder().decode(SoundSettings.self, from: data) {
            return savedSettings
        } else {
            return SoundSettings()
        }
    }() {
        didSet {
            saveSoundSettings()
        }
    }

    // Log entries
    @Published var logEntries: [String] = []

    var preferencesWindow: NSWindow?

    // Save commands to UserDefaults
    func saveCommands() {
        if let commandsData = try? JSONEncoder().encode(commandItems) {
            UserDefaults.standard.set(commandsData, forKey: "commandItems")
        }
    }

    // Save sound settings to UserDefaults
    private func saveSoundSettings() {
        if let soundSettingsData = try? JSONEncoder().encode(soundSettings) {
            UserDefaults.standard.set(soundSettingsData, forKey: "soundSettings")
        }
    }

    // Load commands from a file
    func loadCommandsFromFile() -> Bool {
        let openPanel = NSOpenPanel()
        openPanel.allowedContentTypes = [.json]
        openPanel.allowsMultipleSelection = false
        openPanel.canChooseDirectories = false
        openPanel.canChooseFiles = true
        
        if openPanel.runModal() == .OK {
            if let url = openPanel.url {
                do {
                    let data = try Data(contentsOf: url)
                    let decoder = JSONDecoder()
                    let loadedData = try decoder.decode(SavedData.self, from: data)
                    self.commandItems = loadedData.commandItems
                    self.soundSettings = loadedData.soundSettings
                    NotificationCenter.default.post(name: Notification.Name("CommandsUpdated"), object: nil)
                    return true
                } catch {
                    print("Error loading profile: \(error)")
                    return false
                }
            }
        }
        return false
    }

    // Save commands to a file
    func saveCommandsToFile() -> Bool {
        let savePanel = NSSavePanel()
        savePanel.allowedContentTypes = [.json]
        savePanel.level = .modalPanel
        
        if savePanel.runModal() == .OK {
            if let url = savePanel.url {
                let savedData = SavedData(commandItems: self.commandItems, soundSettings: self.soundSettings)
                do {
                    let data = try JSONEncoder().encode(savedData)
                    try data.write(to: url)
                    return true
                } catch {
                    print("Failed to save profile to file: \(error)")
                    return false
                }
            }
        }
        return false
    }

    // Add a new log entry
    func addToLog(commandName: String, success: Bool, error: String? = nil) {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "MM/dd/yy HH:mm:ss"
        let timestamp = dateFormatter.string(from: Date())
        let logEntry: String
        
        if success {
            logEntry = "\(timestamp) - Successfully executed: \(commandName)"
        } else {
            logEntry = "\(timestamp) - Failed to execute: \(commandName): \(error ?? "Unknown error")"
        }
        
        logEntries.append(logEntry)
    }

    // Clear all log entries
    func clearLog() {
        logEntries.removeAll()
    }
}

// Models for commands and sound settings
struct CommandItem: Identifiable, Codable {
    let id: UUID
    var name: String
    var command: String

    init(name: String = "New Command", command: String = "") {
        self.id = UUID()
        self.name = name
        self.command = command
    }
}

struct SoundSettings: Codable {
    var playSounds: Bool = true
    var soundVolume: Double = 0.5
}

struct SavedData: Codable {
    let commandItems: [CommandItem]
    let soundSettings: SoundSettings
}
