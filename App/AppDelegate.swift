//
//  AppDelegate.swift
//
//  Shortkit
//  Created by Lucas Radouch
//  lucasradouch.com
//

import AppKit
import SwiftUI

class AppDelegate: NSObject, NSApplicationDelegate {
    var menuBar: MenuBar!
    let commandStore = CommandStore()

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
        AppNotifications.prepare()

        menuBar = MenuBar(commandStore: commandStore)
        CommandExecutor.shared.commandStore = commandStore
        BackgroundService.shared.commandStore = commandStore
    }
    
    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        return false
    }
}
