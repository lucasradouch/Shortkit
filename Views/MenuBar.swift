//
//  MenuBar.swift
//
//  Shortkit
//  Created by Lucas Radouch
//  lucasradouch.com
//

import AppKit
import SwiftUI

class MenuBar: NSObject {
    let statusBarItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
    private var baseIcon: NSImage?
    private var flashToken = 0
    let commandStore: CommandStore
    private let commandExecutor: CommandExecutor
    
    init(commandStore: CommandStore) {
        self.commandStore = commandStore
        self.commandExecutor = CommandExecutor(commandStore: commandStore)
        super.init()
        setupMenuBarIcon()
        setupMenu()
        
        // Add observers for command updates
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(setupMenu),
            name: Notification.Name("CommandsUpdated"),
            object: nil
        )
        
        // Also observe UserDefaults changes
        UserDefaults.standard.addObserver(
            self,
            forKeyPath: "commandItems",
            options: [.new],
            context: nil
        )
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
        UserDefaults.standard.removeObserver(self, forKeyPath: "commandItems")
    }
    
    override func observeValue(forKeyPath keyPath: String?,
                             of object: Any?,
                             change: [NSKeyValueChangeKey : Any]?,
                             context: UnsafeMutableRawPointer?) {
        if keyPath == "commandItems" {
            DispatchQueue.main.async {
                self.setupMenu()
            }
        }
    }
    
    private func setupMenuBarIcon() {
        guard let button = statusBarItem.button else { return }
        let icon = NSImage(named: "MenuBarIcon") ?? NSImage(systemSymbolName: "terminal", accessibilityDescription: nil)
        icon?.isTemplate = true
        icon?.size = NSSize(width: 18, height: 18)
        baseIcon = icon
        button.image = icon
        button.imagePosition = .imageOnly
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
        
        let preferencesItem = NSMenuItem(title: "Settings…", action: #selector(openPreferences), keyEquivalent: ",")
        preferencesItem.target = self
        menu.addItem(preferencesItem)
        
        menu.addItem(NSMenuItem.separator())
        
        let quitItem = NSMenuItem(title: "Quit", action: #selector(quitApp), keyEquivalent: "q")
        quitItem.target = self
        menu.addItem(quitItem)
        
        statusBarItem.menu = menu
    }
    
    @objc private func executeCommand(_ sender: NSMenuItem) {
        if let commandItem = commandStore.commandItems.first(where: { $0.name == sender.title }) {
            commandExecutor.execute(commandItem: commandItem) { _, signal in
                self.blink(signal)
            }
        }
    }
    
    @objc func openPreferences() {
        MainWindow.shared.showPreferences(commandStore: commandStore)
    }
    
    @objc private func quitApp() {
        NSApplication.shared.terminate(self)
    }
    
    private func blink(_ signal: String) {
        let color: NSColor
        switch signal {
        case "success": color = .systemGreen
        case "warning": color = .systemYellow
        default: color = .systemRed
        }
        flashToken += 1
        let token = flashToken
        paint(color)
        let steps: [(TimeInterval, Bool)] = [(0.16, false), (0.34, true), (1.15, false)]
        for step in steps {
            DispatchQueue.main.asyncAfter(deadline: .now() + step.0) { [weak self] in
                guard let self, self.flashToken == token else { return }
                if step.1 {
                    self.paint(color)
                } else {
                    self.restoreIcon()
                }
            }
        }
    }

    private func paint(_ color: NSColor) {
        guard let button = statusBarItem.button, let baseIcon else { return }
        button.image = MenuBarIcon.tinted(baseIcon, color: color)
        button.contentTintColor = color
    }

    private func restoreIcon() {
        statusBarItem.button?.contentTintColor = nil
        statusBarItem.button?.image = baseIcon
    }
}

enum MenuBarIcon {
    static func tinted(_ image: NSImage, color: NSColor) -> NSImage {
        let result = NSImage(size: image.size, flipped: false) { rect in
            image.draw(in: rect)
            color.set()
            rect.fill(using: .sourceAtop)
            return true
        }
        result.isTemplate = false
        return result
    }
}
    

