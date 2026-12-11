//
//  CommandStore.swift
//
//  Shortkit
//  Created by Lucas Radouch
//  lucasradouch.com
//

import Foundation
import SwiftUI
import UserNotifications

// Model definitions
struct SavedData: Codable {
    let commandItems: [CommandItem]
    let soundSettings: SoundSettings
    var notificationSettings: NotificationSettings

    init(commandItems: [CommandItem], soundSettings: SoundSettings, notificationSettings: NotificationSettings = NotificationSettings()) {
        self.commandItems = commandItems
        self.soundSettings = soundSettings
        self.notificationSettings = notificationSettings
    }

    enum CodingKeys: String, CodingKey {
        case commandItems, soundSettings, notificationSettings
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        commandItems = try container.decode([CommandItem].self, forKey: .commandItems)
        soundSettings = try container.decode(SoundSettings.self, forKey: .soundSettings)
        notificationSettings = try container.decodeIfPresent(NotificationSettings.self, forKey: .notificationSettings) ?? NotificationSettings()
    }
}

struct NotificationSettings: Codable {
    var showNotifications: Bool = true
}

enum CommandCheck {
    case ok
    case typo
    case blocked
}

enum CommandHealth: String {
    case success
    case warning
    case blocked
}

struct CommandItem: Identifiable, Codable {
    var id: UUID
    var name: String
    var command: String
    
    init(name: String = "New Command", command: String = "") {
        self.id = UUID()
        self.name = name
        self.command = command
    }
}

struct SoundSettings: Codable {
    var playSounds: Bool
    var soundVolume: Double
    
    init(playSounds: Bool = true, soundVolume: Double = 50.0) {
        self.playSounds = playSounds
        self.soundVolume = soundVolume
    }
}

// CommandStore class implementation
class CommandStore: ObservableObject {
    // Commands managed in the app
    @Published var commandItems: [CommandItem] = [] {
        didSet {
            for item in commandItems {
                if let previous = knownCommands[item.id], previous != item.command {
                    outcomes.removeValue(forKey: item.id)
                }
            }
            let ids = Set(commandItems.map(\.id))
            let filtered = outcomes.filter { ids.contains($0.key) }
            if filtered.count != outcomes.count {
                outcomes = filtered
            }
            knownCommands = Dictionary(uniqueKeysWithValues: commandItems.map { ($0.id, $0.command) })
            saveCommands()
            saveOutcomes()
            refreshChecks()
        }
    }

    @Published var outcomes: [UUID: CommandHealth] = CommandStore.storedOutcomes()
    @Published var checks: [UUID: CommandCheck] = [:]
    private var knownCommands: [UUID: String] = [:]
    private var checkGeneration = 0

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

    @Published var notificationSettings: NotificationSettings = {
        if let data = UserDefaults.standard.data(forKey: "notificationSettings"),
           let savedSettings = try? JSONDecoder().decode(NotificationSettings.self, from: data) {
            return savedSettings
        } else {
            return NotificationSettings()
        }
    }() {
        didSet { saveNotificationSettings() }
    }

    // Log entries
    @Published var logEntries: [String] = AppLog.load()

    weak var preferencesWindow: NSWindow?

    init() {
        loadCommands()
        NotificationCenter.default.addObserver(self, 
            selector: #selector(refreshCommands), 
            name: Notification.Name("CommandsUpdated"), 
            object: nil
        )
    }

    @objc private func refreshCommands() {
        loadCommands()
        if let data = UserDefaults.standard.data(forKey: "soundSettings"),
           let saved = try? JSONDecoder().decode(SoundSettings.self, from: data) {
            soundSettings = saved
        }
        if let data = UserDefaults.standard.data(forKey: "notificationSettings"),
           let saved = try? JSONDecoder().decode(NotificationSettings.self, from: data) {
            notificationSettings = saved
        }
    }

    private func loadCommands() {
        if let data = UserDefaults.standard.data(forKey: "commandItems"),
           let savedCommands = try? JSONDecoder().decode([CommandItem].self, from: data) {
            DispatchQueue.main.async {
                self.commandItems = savedCommands
            }
        }
    }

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

    private func saveNotificationSettings() {
        if let data = try? JSONEncoder().encode(notificationSettings) {
            UserDefaults.standard.set(data, forKey: "notificationSettings")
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
                    self.notificationSettings = loadedData.notificationSettings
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
                let savedData = SavedData(commandItems: self.commandItems, soundSettings: self.soundSettings, notificationSettings: self.notificationSettings)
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
        AppLog.keep(&logEntries)
        AppNotifications.post(
            enabled: notificationSettings.showNotifications,
            title: success ? "Command finished" : "Command failed",
            body: commandName
        )
    }

    func clearLog() {
        logEntries.removeAll()
        AppLog.save(logEntries)
    }

    func noteResult(id: UUID, exitCode: Int32?) {
        let health: CommandHealth
        if let exitCode {
            if exitCode == 0 {
                health = .success
            } else if exitCode == 126 || exitCode == 127 {
                health = .blocked
            } else {
                health = .warning
            }
        } else {
            health = .blocked
        }
        outcomes[id] = health
        saveOutcomes()
    }

    func light(for item: CommandItem) -> (color: Color, help: String) {
        let trimmed = item.command.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty || checks[item.id] == .blocked {
            return (.red, "Can't run")
        }
        if checks[item.id] == .typo {
            return (.yellow, "Check the command")
        }
        switch outcomes[item.id] {
        case .success:
            return (.green, "Ran successfully")
        case .warning:
            return (.yellow, "Ran with an error")
        case .blocked:
            return (.red, "Can't run")
        case .none:
            return (.gray, "Not run yet")
        }
    }

    private func refreshChecks() {
        checkGeneration += 1
        let generation = checkGeneration
        let snapshot = commandItems
        DispatchQueue.global(qos: .utility).async {
            var next: [UUID: CommandCheck] = [:]
            for item in snapshot {
                next[item.id] = CommandProbe.check(item.command)
            }
            DispatchQueue.main.async {
                guard generation == self.checkGeneration else { return }
                self.checks = next
            }
        }
    }

    private func saveOutcomes() {
        let raw = Dictionary(uniqueKeysWithValues: outcomes.map { ($0.key.uuidString, $0.value.rawValue) })
        UserDefaults.standard.set(raw, forKey: "commandOutcomes")
    }

    private static func storedOutcomes() -> [UUID: CommandHealth] {
        guard let raw = UserDefaults.standard.dictionary(forKey: "commandOutcomes") as? [String: String] else {
            return [:]
        }
        var loaded: [UUID: CommandHealth] = [:]
        for (key, value) in raw {
            guard let id = UUID(uuidString: key), let health = CommandHealth(rawValue: value) else { continue }
            loaded[id] = health
        }
        return loaded
    }
}

enum AppLog {
    static let limit = 300

    static func load() -> [String] {
        guard let text = try? String(contentsOf: fileURL, encoding: .utf8), !text.isEmpty else { return [] }
        return Array(text.split(separator: "\n", omittingEmptySubsequences: true).map(String.init).suffix(limit))
    }

    static func save(_ entries: [String]) {
        let kept = entries.suffix(limit).joined(separator: "\n")
        try? kept.write(to: fileURL, atomically: true, encoding: .utf8)
    }

    static func keep(_ entries: inout [String]) {
        if entries.count > limit {
            entries.removeFirst(entries.count - limit)
        }
        save(entries)
    }

    private static var fileURL: URL {
        let folder = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent(Bundle.main.bundleIdentifier ?? "Shortkit", isDirectory: true)
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        return folder.appendingPathComponent("log.txt")
    }
}
