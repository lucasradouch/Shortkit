//
//  ProfileManager.swift
//
//  Shortkit
//  Created by Lucas Radouch
//  lucasradouch.com
//

import Foundation
import AppKit

enum ProfileResult {
    case success
    case cancelled
    case failed
}

class ProfileManager {
    static let shared = ProfileManager()
    private init() {}

    func importProfile() -> ProfileResult {
        let openPanel = NSOpenPanel()
        openPanel.allowedContentTypes = [.json]
        openPanel.allowsMultipleSelection = false
        openPanel.canChooseDirectories = false
        openPanel.canChooseFiles = true
        openPanel.prompt = "Import"

        guard openPanel.runModal() == .OK, let url = openPanel.url else { return .cancelled }
        do {
            let savedData = try JSONDecoder().decode(SavedData.self, from: Data(contentsOf: url))
            if let encodedCommands = try? JSONEncoder().encode(savedData.commandItems) {
                UserDefaults.standard.set(encodedCommands, forKey: "commandItems")
            }
            if let encodedSettings = try? JSONEncoder().encode(savedData.soundSettings) {
                UserDefaults.standard.set(encodedSettings, forKey: "soundSettings")
            }
            if let encodedNotifications = try? JSONEncoder().encode(savedData.notificationSettings) {
                UserDefaults.standard.set(encodedNotifications, forKey: "notificationSettings")
            }
            NotificationCenter.default.post(name: Notification.Name("CommandsUpdated"), object: nil)
            return .success
        } catch {
            return .failed
        }
    }

    func exportProfile() -> ProfileResult {
        let commandItems: [CommandItem]
        if let data = UserDefaults.standard.data(forKey: "commandItems"),
           let saved = try? JSONDecoder().decode([CommandItem].self, from: data) {
            commandItems = saved
        } else {
            commandItems = []
        }
        let soundSettings: SoundSettings
        if let data = UserDefaults.standard.data(forKey: "soundSettings"),
           let saved = try? JSONDecoder().decode(SoundSettings.self, from: data) {
            soundSettings = saved
        } else {
            soundSettings = SoundSettings()
        }
        let notificationSettings: NotificationSettings
        if let data = UserDefaults.standard.data(forKey: "notificationSettings"),
           let saved = try? JSONDecoder().decode(NotificationSettings.self, from: data) {
            notificationSettings = saved
        } else {
            notificationSettings = NotificationSettings()
        }

        let savedData = SavedData(commandItems: commandItems, soundSettings: soundSettings, notificationSettings: notificationSettings)
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        guard let jsonData = try? encoder.encode(savedData) else { return .failed }

        let savePanel = NSSavePanel()
        savePanel.allowedContentTypes = [.json]
        savePanel.nameFieldStringValue = "shortkit_profile.json"
        savePanel.prompt = "Export"
        guard savePanel.runModal() == .OK, let url = savePanel.url else { return .cancelled }
        do {
            try jsonData.write(to: url)
            return .success
        } catch {
            return .failed
        }
    }
} 