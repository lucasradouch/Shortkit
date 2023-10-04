//
//  SettingsTab.swift
//
//  Shortkit
//  Created by Lucas Radouch
//  lucasradouch.com
//

import SwiftUI

struct SettingsTab: View {
    @EnvironmentObject var commandStore: CommandStore
    @State private var showingImportAlert = false
    @State private var importSuccess = false
    @State private var showingExportAlert = false
    @State private var exportSuccess = false

    private func openLoginItemsPreferences() {
        if let url = URL(string: "x-apple.systempreferences:com.apple.LoginItems-Settings.extension") {
            NSWorkspace.shared.open(url)
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 30) {
            // Profile Management Section
            GroupBox {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Profile Management")
                        .font(.headline)
                    
                    Text("Import and export your command configurations")
                        .foregroundColor(.secondary)
                        .font(.callout)
                    
                    HStack {
                        Spacer()
                        Button("Import Profile") {
                            importSuccess = commandStore.loadCommandsFromFile()
                            showingImportAlert = true
                        }
                        .frame(width: 120)
                        .alert(isPresented: $showingImportAlert) {
                            Alert(
                                title: Text(importSuccess ? "Success" : "Error"),
                                message: Text(importSuccess ? 
                                    "Profile was successfully imported." : 
                                    "Failed to import profile. Please check the file format and try again."),
                                dismissButton: .default(Text("OK"))
                            )
                        }
                        
                        Button("Export Profile") {
                            exportSuccess = commandStore.saveCommandsToFile()
                            showingExportAlert = true
                        }
                        .frame(width: 120)
                        .alert(isPresented: $showingExportAlert) {
                            Alert(
                                title: Text(exportSuccess ? "Success" : "Error"),
                                message: Text(exportSuccess ? 
                                    "Profile was successfully exported." : 
                                    "Failed to export profile. Please try again."),
                                dismissButton: .default(Text("OK"))
                            )
                        }
                        Spacer()
                    }
                    .padding(.top, 4)
                }
                .padding(.vertical, 12)
            }
            .frame(width: 500)
            
            // Startup Section
            GroupBox {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Startup Settings")
                        .font(.headline)
                    
                    Text("Configure Shortkit to launch automatically")
                        .foregroundColor(.secondary)
                        .font(.callout)
                    
                    HStack {
                        Spacer()
                        Button("Open System Settings") {
                            openLoginItemsPreferences()
                        }
                        .frame(width: 200)
                        .help("Opens System Settings to configure Shortkit's startup behavior")
                        Spacer()
                    }
                }
                .padding(.vertical, 12)
            }
            .frame(width: 500)
            
            // Sound Settings Section
            GroupBox {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Sound Feedback")
                        .font(.headline)
                    
                    Text("Configure audio feedback for command execution")
                        .foregroundColor(.secondary)
                        .font(.callout)
                    
                    Toggle("Play Sounds", isOn: $commandStore.soundSettings.playSounds)
                        .padding(.vertical, 4)
                    
                    Divider()
                    
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("Volume")
                                .font(.body)
                            Spacer()
                            Text(commandStore.soundSettings.playSounds ? 
                                "\(Int(commandStore.soundSettings.soundVolume))%" : "Muted")
                                .foregroundColor(.secondary)
                        }
                        
                        Slider(
                            value: $commandStore.soundSettings.soundVolume,
                            in: 0...100,
                            step: 10
                        ) { }
                    }
                    .padding(.top, 4)
                    .disabled(!commandStore.soundSettings.playSounds)
                    .opacity(commandStore.soundSettings.playSounds ? 1.0 : 0.5)
                }
                .padding(.vertical, 12)
            }
            .frame(width: 500)
            
            Spacer()
        }
        .frame(maxWidth: .infinity, alignment: .center)
        .padding(30)
    }
}

struct SettingsTab_Previews: PreviewProvider {
    static var previews: some View {
        SettingsTab().environmentObject(CommandStore())
    }
}
