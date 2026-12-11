//
//  AppConfig.swift
//
//  Shortkit
//  Created by Lucas Radouch
//  lucasradouch.com
//
    
import AppKit

struct AppConfig {
    static let preferencesWindowRect = NSRect(x: 0, y: 0, width: 680, height: 520)
    static let windowStyleMask: NSWindow.StyleMask = [.titled, .closable, .miniaturizable]
    static let windowTitle = "Shortkit"
}
