//
//  MainWindow.swift
//
//  Shortkit
//  Created by Lucas Radouch
//  lucasradouch.com
//
    
import AppKit
import SwiftUI

class MainWindow: NSObject {
    static let shared = MainWindow()
    private var retainedWindow: NSWindow?
    
    private override init() {
        super.init()
    }
    
    func showPreferences(commandStore: CommandStore) {
        if let existingWindow = commandStore.preferencesWindow {
            existingWindow.makeKeyAndOrderFront(nil)
            NSApp.activate(ignoringOtherApps: true)
            retainedWindow = existingWindow
        } else {
            let window = NSWindow(
                contentRect: AppConfig.preferencesWindowRect,
                styleMask: AppConfig.windowStyleMask,
                backing: .buffered,
                defer: false
            )
            window.title = AppConfig.windowTitle
            window.center()
            AppWindow.configure(window)

            let contentView = TabsView().environmentObject(commandStore)
            let hostingView = NSHostingView(rootView: contentView)
            window.contentView = hostingView
            window.makeKeyAndOrderFront(nil)
            NSApp.activate(ignoringOtherApps: true)
            
            retainedWindow = window
            commandStore.preferencesWindow = window
        }
    }
}

enum AppWindow {
    static func configure(_ window: NSWindow) {
        window.isReleasedWhenClosed = false
        window.collectionBehavior = [.moveToActiveSpace]
        window.titlebarSeparatorStyle = .automatic
        if #available(macOS 26.0, *) {
            window.titlebarAppearsTransparent = true
            window.backgroundColor = .windowBackgroundColor
        }
    }
}
    

