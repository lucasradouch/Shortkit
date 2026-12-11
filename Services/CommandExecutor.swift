//
//  CommandExecutor.swift
//
//  Shortkit
//  Created by Lucas Radouch
//  lucasradouch.com
//
    
import Foundation

class CommandExecutor {
    static let shared = CommandExecutor()
    weak var commandStore: CommandStore?
    private let backgroundService: BackgroundService
    
    init(commandStore: CommandStore = CommandStore()) {
        self.commandStore = commandStore
        self.backgroundService = BackgroundService(commandStore: commandStore)
    }
    
    func execute(commandItem: CommandItem, completion: @escaping (Bool, String) -> Void) {
        let commandName = commandItem.name
        let command = commandItem.command

        DispatchQueue.global(qos: .userInitiated).async {
            let process = Process()
            process.executableURL = URL(fileURLWithPath: "/bin/bash")
            process.arguments = ["-c", command]

            let pipe = Pipe()
            process.standardError = pipe
            process.standardOutput = pipe

            do {
                try process.run()
                let outputData = pipe.fileHandleForReading.readDataToEndOfFile()
                process.waitUntilExit()
                let output = String(data: outputData, encoding: .utf8)?
                    .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""

                DispatchQueue.main.async {
                    let status = process.terminationStatus
                    self.commandStore?.noteResult(id: commandItem.id, exitCode: status)
                    let signal = Self.signal(for: status)
                    if status == 0 {
                        self.commandStore?.addToLog(commandName: commandName, success: true)
                        self.backgroundService.playAudioFeedback(success: true)
                        completion(true, signal)
                    } else {
                        let message = output.isEmpty ? "Unknown error" : output
                        self.commandStore?.addToLog(commandName: commandName, success: false, error: message)
                        self.backgroundService.playAudioFeedback(success: false)
                        completion(false, signal)
                    }
                }
            } catch {
                DispatchQueue.main.async {
                    self.commandStore?.noteResult(id: commandItem.id, exitCode: nil)
                    self.commandStore?.addToLog(commandName: commandName, success: false, error: error.localizedDescription)
                    self.backgroundService.playAudioFeedback(success: false)
                    completion(false, "failure")
                }
            }
        }
    }

    static func signal(for exitCode: Int32) -> String {
        if exitCode == 0 { return "success" }
        if exitCode == 126 || exitCode == 127 { return "failure" }
        return "warning"
    }
}

enum CommandProbe {
    private static let builtins: Set<String> = [
        ".", ":", "[", "alias", "bg", "bind", "break", "builtin", "caller", "cd", "command",
        "compgen", "complete", "continue", "declare", "dirs", "disown", "echo", "enable",
        "eval", "exec", "exit", "export", "false", "fc", "fg", "getopts", "hash", "help",
        "history", "jobs", "kill", "let", "local", "logout", "mapfile", "popd", "printf",
        "pushd", "pwd", "read", "readarray", "readonly", "return", "set", "shift", "shopt",
        "source", "suspend", "test", "times", "trap", "true", "type", "typeset", "ulimit",
        "umask", "unalias", "unset", "wait"
    ]

    static func check(_ command: String) -> CommandCheck {
        let trimmed = command.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return .blocked }
        let syntax = Process()
        syntax.executableURL = URL(fileURLWithPath: "/bin/bash")
        syntax.arguments = ["-n", "-c", trimmed]
        syntax.standardOutput = FileHandle.nullDevice
        syntax.standardError = FileHandle.nullDevice
        do {
            try syntax.run()
            syntax.waitUntilExit()
            if syntax.terminationStatus != 0 { return .typo }
        } catch {
            return .blocked
        }
        guard let token = commandToken(in: trimmed) else { return .blocked }
        if token.contains("/") {
            let path = NSString(string: token).expandingTildeInPath
            return FileManager.default.isExecutableFile(atPath: path) ? .ok : .blocked
        }
        if builtins.contains(token) { return .ok }
        let path = ProcessInfo.processInfo.environment["PATH"] ?? "/usr/bin:/bin:/usr/sbin:/sbin:/usr/local/bin"
        for directory in path.split(separator: ":") where !directory.isEmpty {
            let candidate = URL(fileURLWithPath: String(directory)).appendingPathComponent(token).path
            if FileManager.default.isExecutableFile(atPath: candidate) { return .ok }
        }
        return .blocked
    }

    private static func commandToken(in command: String) -> String? {
        var tokens: [String] = []
        var current = ""
        var quote: Character?
        for character in command {
            if let active = quote {
                if character == active {
                    quote = nil
                } else {
                    current.append(character)
                }
                continue
            }
            if character == "\"" || character == "'" {
                quote = character
                continue
            }
            if character.isWhitespace {
                if !current.isEmpty {
                    tokens.append(current)
                    current = ""
                }
                continue
            }
            current.append(character)
        }
        if !current.isEmpty { tokens.append(current) }
        for token in tokens {
            if token.contains("="), !token.contains("/"), !token.hasPrefix("=") { continue }
            return token
        }
        return nil
    }
}
    

