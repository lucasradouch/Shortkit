//
//  StatusBarMenu.swift
//
//  Shortkit
//  Created by Lucas Radouch
//  lucasradouch.com
//

import AppKit
import SwiftUI

class StatusBarMenu: NSObject {
    let statusBarItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
    let commandStore: CommandStore
    private var originalIcon: NSImage?

    init(commandStore: CommandStore) {
        self.commandStore = commandStore
        super.init()
        setupMenu()
        NotificationCenter.default.addObserver(self, selector: #selector(setupMenu), name: Notification.Name("CommandsUpdated"), object: nil)
    }

    @objc private func setupMenu() {
        let menu = NSMenu()

        // Add commands to the menu
        for commandItem in commandStore.commandItems {
            let menuItem = NSMenuItem(title: commandItem.name, action: #selector(executeCommand(_:)), keyEquivalent: "")
            menuItem.representedObject = commandItem.command
            menuItem.target = self
            menu.addItem(menuItem)
        }

        menu.addItem(NSMenuItem.separator())

        // Preferences item
        let preferencesItem = NSMenuItem(title: "Preferences", action: #selector(openPreferences), keyEquivalent: "")
        preferencesItem.target = self
        menu.addItem(preferencesItem)

        menu.addItem(NSMenuItem.separator())

        // Quit item
        let quitItem = NSMenuItem(title: "Quit", action: #selector(quitApp), keyEquivalent: "")
        quitItem.target = self
        menu.addItem(quitItem)

        // Assign the menu to the status bar
        statusBarItem.menu = menu

        // Set the icon
        if let button = statusBarItem.button {
            if let icon = NSImage(named: "ShortkitLogo") {
                icon.isTemplate = true
                button.image = icon
                button.imageScaling = .scaleProportionallyDown
                originalIcon = icon
            } else {
                print("Error: Menu bar icon not found!")
            }
        }
    }

    @objc private func executeCommand(_ sender: NSMenuItem) {
        if let commandItem = commandStore.commandItems.first(where: { $0.name == sender.title }) {
            let process = Process()
            process.launchPath = "/bin/bash"
            process.arguments = ["-c", commandItem.command]
            
            let errorPipe = Pipe()
            let outputPipe = Pipe()
            process.standardError = errorPipe
            process.standardOutput = outputPipe
            
            do {
                try process.run()
                process.waitUntilExit()
                
                if process.terminationStatus == 0 {
                    commandStore.addToLog(commandName: commandItem.name, success: true)
                    playAudioFeedback(success: true)
                    provideFeedback(success: true)
                } else {
                    let errorData = errorPipe.fileHandleForReading.readDataToEndOfFile()
                    let outputData = outputPipe.fileHandleForReading.readDataToEndOfFile()
                    let errorMessage = String(data: errorData, encoding: .utf8) ?? ""
                    let outputMessage = String(data: outputData, encoding: .utf8) ?? ""
                    let fullError = [errorMessage, outputMessage]
                        .filter { !$0.isEmpty }
                        .joined(separator: "\n")
                        .trimmingCharacters(in: .whitespacesAndNewlines)
                    
                    commandStore.addToLog(commandName: commandItem.name, success: false, error: fullError.isEmpty ? "Unknown error" : fullError)
                    playAudioFeedback(success: false)
                    provideFeedback(success: false)
                }
            } catch {
                commandStore.addToLog(commandName: commandItem.name, success: false, error: error.localizedDescription)
                playAudioFeedback(success: false)
                provideFeedback(success: false)
            }
        }
    }

    private func provideFeedback(success: Bool) {
        guard let button = statusBarItem.button else { return }
        
        // Create temporary colored version of the icon
        if let icon = NSImage(named: "ShortkitLogo") {
            icon.isTemplate = false // Temporarily disable template mode
            let tintedIcon = icon.copy() as! NSImage
            
            tintedIcon.lockFocus()
            (success ? NSColor.systemGreen : NSColor.systemRed).set()
            NSRect(origin: .zero, size: tintedIcon.size).fill(using: .sourceAtop)
            tintedIcon.unlockFocus()
            
            // Apply tinted icon
            button.image = tintedIcon
            
            // Reset to template icon after delay
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                let originalIcon = NSImage(named: "ShortkitLogo")
                originalIcon?.isTemplate = true
                button.image = originalIcon
            }
        }
    }

    private func playAudioFeedback(success: Bool) {
        guard commandStore.soundSettings.playSounds else { return }
        let soundFileName = success ? "FeedbackSuccess" : "FeedbackError"
        if let sound = NSSound(named: soundFileName) {
            // Convert percentage (0-100) to float (0.0-1.0)
            sound.volume = Float(commandStore.soundSettings.soundVolume / 100.0)
            sound.play()
        } else {
            print("Failed to play sound: \(soundFileName)")
        }
    }

    @objc func openPreferences() {
        if let existingWindow = commandStore.preferencesWindow {
            existingWindow.makeKeyAndOrderFront(nil)
            NSApp.activate(ignoringOtherApps: true)
        } else {
            let window = NSWindow(
                contentRect: NSRect(x: 0, y: 0, width: 800, height: 500),
                styleMask: [.titled, .closable, .miniaturizable],
                backing: .buffered,
                defer: false
            )
            window.title = "Shortkit Preferences"
            window.center()
            window.contentView = NSHostingView(rootView: TabsView().environmentObject(commandStore))
            window.makeKeyAndOrderFront(nil)
            NSApp.activate(ignoringOtherApps: true)
            commandStore.preferencesWindow = window
        }
    }

    @objc private func quitApp() {
        NSApplication.shared.terminate(self)
    }
}

extension StatusBarMenu: NSWindowDelegate {
    func windowWillClose(_ notification: Notification) {
        commandStore.preferencesWindow = nil
    }
}
