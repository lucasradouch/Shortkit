//
//  ShortkitApp.swift
//
//  Shortkit
//  Created by Lucas Radouch
//  lucasradouch.com
//

import SwiftUI

@main
struct ShortkitApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        Settings {
            EmptyView() // Prevents default app window from displaying
        }
    }
}
