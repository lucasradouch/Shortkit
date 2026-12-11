//
//  SettingsTab.swift
//
//  Shortkit
//  Created by Lucas Radouch
//  lucasradouch.com
//

import SwiftUI
import ServiceManagement

struct SettingsTab: View {
    @EnvironmentObject var commandStore: CommandStore
    @State private var showingAlert = false
    @State private var alertTitle = ""
    @State private var alertMessage = ""
    @State private var notificationStatus = "Checking…"
    @State private var opensAtLogin = false
    @State private var loginDetail = "Launch when you sign in."
    @State private var loginNeedsSettings = true

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            section(title: "Profile", detail: "Import and export your configuration") {
                HStack(spacing: 8) {
                    Button("Import") {
                        finish(
                            ProfileManager.shared.importProfile(),
                            success: "Profile was successfully imported.",
                            failure: "Failed to import profile. Please check the file format and try again."
                        )
                    }
                    Button("Export") {
                        finish(
                            ProfileManager.shared.exportProfile(),
                            success: "Profile was successfully exported.",
                            failure: "Failed to export profile. Please try again."
                        )
                    }
                }
            }
            Divider()
            section(title: "Open at Login", detail: loginDetail) {
                startupControl
            }
            Divider()
            section(title: "Notifications", detail: notificationStatus) {
                VStack(alignment: .trailing, spacing: 8) {
                    Toggle("Show Notifications", isOn: $commandStore.notificationSettings.showNotifications)
                        .labelsHidden()
                        .onChange(of: commandStore.notificationSettings.showNotifications) { enabled in
                            if enabled { notificationsTurnedOn() }
                        }
                    Button("System Settings") {
                        AppNotifications.openSystemSettings()
                    }
                }
            }
            Divider()
            section(title: "Sound", detail: "Glass for success, Basso for failure") {
                Toggle("Play Sounds", isOn: $commandStore.soundSettings.playSounds)
                    .labelsHidden()
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 28)
        .padding(.top, 12)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .onAppear {
            refreshNotificationStatus(requestIfNeeded: true)
            refreshLogin()
        }
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in
            refreshNotificationStatus()
            refreshLogin()
        }
        .onReceive(NotificationCenter.default.publisher(for: NSWindow.didBecomeKeyNotification)) { _ in
            refreshNotificationStatus()
        }
        .alert(isPresented: $showingAlert) {
            Alert(title: Text(alertTitle), message: Text(alertMessage), dismissButton: .default(Text("OK")))
        }
    }

    private var startupControl: some View {
        VStack(alignment: .trailing, spacing: 8) {
            if LoginItemController.canRegister {
                Toggle("Open at Login", isOn: Binding(
                    get: { opensAtLogin },
                    set: { setLogin($0) }
                ))
                .labelsHidden()
            }
            if loginNeedsSettings {
                Button("System Settings") {
                    LoginItemController.openSystemSettings()
                }
            }
        }
    }

    private func section<Control: View>(title: String, detail: String, @ViewBuilder control: () -> Control) -> some View {
        HStack(alignment: .center, spacing: 24) {
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                Text(detail)
                    .font(.callout)
                    .foregroundColor(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 12)
            control()
        }
        .padding(.vertical, 18)
    }

    private func setLogin(_ enabled: Bool) {
        if LoginItemController.setEnabled(enabled) {
            refreshLogin()
            if enabled && LoginItemController.needsSettingsLink() {
                LoginItemController.openSystemSettings()
            }
        } else {
            opensAtLogin = false
            loginDetail = "Couldn’t add this app. Use System Settings."
            loginNeedsSettings = true
        }
    }

    private func refreshLogin() {
        opensAtLogin = LoginItemController.isOn()
        loginDetail = LoginItemController.detail()
        loginNeedsSettings = LoginItemController.needsSettingsLink()
    }

    private func finish(_ result: ProfileResult, success: String, failure: String) {
        switch result {
        case .cancelled:
            return
        case .success:
            alertTitle = "Success"
            alertMessage = success
            showingAlert = true
        case .failed:
            alertTitle = "Error"
            alertMessage = failure
            showingAlert = true
        }
    }

    private func refreshNotificationStatus(requestIfNeeded: Bool = false) {
        AppNotifications.currentAccess { access in
            notificationStatus = Self.label(for: access)
            if requestIfNeeded && access == .notDetermined && commandStore.notificationSettings.showNotifications {
                AppNotifications.requestAccess { _ in
                    refreshNotificationStatus()
                }
            }
        }
    }

    private func notificationsTurnedOn() {
        AppNotifications.currentAccess { access in
            switch access {
            case .blocked:
                notificationStatus = Self.label(for: access)
                AppNotifications.openSystemSettings()
            case .notDetermined:
                AppNotifications.requestAccess { _ in
                    refreshNotificationStatus()
                }
            case .allowed:
                refreshNotificationStatus()
            }
        }
    }

    private static func label(for access: NotificationAccess) -> String {
        switch access {
        case .allowed:
            return "Allowed in System Settings"
        case .blocked:
            return "Blocked in System Settings"
        case .notDetermined:
            return "Not allowed yet"
        }
    }
}

enum LoginItemController {
    static var canRegister: Bool {
        if #available(macOS 13.0, *) { return true }
        return false
    }

    static func isOn() -> Bool {
        guard #available(macOS 13.0, *) else { return false }
        switch SMAppService.mainApp.status {
        case .enabled, .requiresApproval:
            return true
        default:
            return false
        }
    }

    static func detail() -> String {
        guard #available(macOS 13.0, *) else {
            return "Add this app in Login Items."
        }
        switch SMAppService.mainApp.status {
        case .enabled:
            return "Opens when you sign in."
        case .requiresApproval:
            return "Allow it in System Settings to finish."
        default:
            return "Launch when you sign in."
        }
    }

    static func needsSettingsLink() -> Bool {
        guard #available(macOS 13.0, *) else { return true }
        return SMAppService.mainApp.status != .enabled
    }

    static func setEnabled(_ enabled: Bool) -> Bool {
        guard #available(macOS 13.0, *) else { return false }
        do {
            if enabled {
                try SMAppService.mainApp.register()
            } else {
                try SMAppService.mainApp.unregister()
            }
            return true
        } catch {
            return false
        }
    }

    static func openSystemSettings() {
        if let url = URL(string: "x-apple.systempreferences:com.apple.LoginItems-Settings.extension") {
            NSWorkspace.shared.open(url)
        }
    }
}

struct SettingsTab_Previews: PreviewProvider {
    static var previews: some View {
        SettingsTab()
            .environmentObject(CommandStore())
    }
}
