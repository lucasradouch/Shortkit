//
//  AppDelegate.swift
//
//  Shortkit
//  Created by Lucas Radouch
//  lucasradouch.com
//

import AppKit

class AppDelegate: NSObject, NSApplicationDelegate {
    var statusBarMenu: StatusBarMenu!

    func applicationDidFinishLaunching(_ notification: Notification) {
        // Set the app to run in the menu bar only
        NSApp.setActivationPolicy(.accessory)

        // Initialize the menu bar
        statusBarMenu = StatusBarMenu(commandStore: CommandStore())
    }
}
