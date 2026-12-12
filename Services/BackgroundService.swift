//
//  BackgroundService.swift
//
//  Shortkit
//  Created by Lucas Radouch
//  lucasradouch.com
//
    
import AppKit
import UserNotifications

class BackgroundService {
    static let shared = BackgroundService()
    weak var commandStore: CommandStore?
    
    init(commandStore: CommandStore = CommandStore()) {
        self.commandStore = commandStore
    }
    
    func playAudioFeedback(success: Bool) {
        guard let soundSettings = commandStore?.soundSettings,
              soundSettings.playSounds else { return }
        
        let soundName = success ? "Glass" : "Basso"
        if let sound = NSSound(named: NSSound.Name(soundName)) {
            sound.volume = 1
            sound.play()
        }
    }
}

enum NotificationAccess {
    case allowed
    case blocked
    case notDetermined
}

private final class NotificationPresenter: NSObject, UNUserNotificationCenterDelegate {
    static let shared = NotificationPresenter()

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        completionHandler([.banner, .list])
    }
}

enum AppNotifications {
    static func prepare() {
        UNUserNotificationCenter.current().delegate = NotificationPresenter.shared
    }

    static func post(enabled: Bool, title: String, body: String) {
        guard enabled else { return }
        prepare()
        let center = UNUserNotificationCenter.current()
        center.getNotificationSettings { settings in
            let deliver = {
                let content = UNMutableNotificationContent()
                content.title = title
                content.body = body
                center.add(UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: nil))
            }
            switch access(from: settings) {
            case .allowed:
                deliver()
            case .notDetermined:
                DispatchQueue.main.async {
                    requestAccess { updated in
                        if updated == .allowed { deliver() }
                    }
                }
            case .blocked:
                break
            }
        }
    }

    static func requestAccess(completion: ((NotificationAccess) -> Void)? = nil) {
        let work = {
            prepare()
            let center = UNUserNotificationCenter.current()
            center.getNotificationSettings { settings in
                if access(from: settings) == .allowed {
                    DispatchQueue.main.async { completion?(.allowed) }
                    return
                }
                DispatchQueue.main.async {
                    let previous = NSApp.activationPolicy()
                    NSApp.setActivationPolicy(.regular)
                    NSApp.activate(ignoringOtherApps: true)
                    center.requestAuthorization(options: [.alert, .sound]) { _, _ in
                        DispatchQueue.main.async {
                            if previous != .regular {
                                NSApp.setActivationPolicy(previous)
                            }
                            center.getNotificationSettings { updated in
                                let result = access(from: updated)
                                DispatchQueue.main.async { completion?(result) }
                            }
                        }
                    }
                }
            }
        }
        if Thread.isMainThread {
            work()
        } else {
            DispatchQueue.main.async(execute: work)
        }
    }

    static func askToEnable(completion: ((NotificationAccess) -> Void)? = nil) {
        currentAccess { before in
            if before == .allowed {
                openSystemSettings()
                completion?(.allowed)
                return
            }
            requestAccess { after in
                if after != .allowed {
                    openSystemSettings()
                }
                completion?(after)
            }
        }
    }

    static func currentAccess(completion: @escaping (NotificationAccess) -> Void) {
        prepare()
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            DispatchQueue.main.async { completion(access(from: settings)) }
        }
    }

    static func access(from settings: UNNotificationSettings) -> NotificationAccess {
        if settings.authorizationStatus == .denied {
            return .blocked
        }
        let visible = settings.alertSetting == .enabled
            || settings.notificationCenterSetting == .enabled
            || settings.lockScreenSetting == .enabled
        switch settings.authorizationStatus {
        case .authorized, .provisional, .ephemeral:
            return visible ? .allowed : .blocked
        case .notDetermined:
            return visible ? .allowed : .notDetermined
        case .denied:
            return .blocked
        @unknown default:
            return visible ? .allowed : .notDetermined
        }
    }

    static func openSystemSettings() {
        let bundleID = Bundle.main.bundleIdentifier ?? ""
        let encoded = bundleID.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? bundleID
        let candidates = [
            "x-apple.systempreferences:com.apple.Notifications-Settings.extension?id=\(encoded)",
            "x-apple.systempreferences:com.apple.preference.notifications?id=\(encoded)",
            "x-apple.systempreferences:com.apple.Notifications-Settings.extension"
        ]
        for candidate in candidates {
            guard let url = URL(string: candidate) else { continue }
            if NSWorkspace.shared.open(url) { return }
        }
    }
}
    

