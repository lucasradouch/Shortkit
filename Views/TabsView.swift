//
//  TabsView.swift
//
//  Shortkit
//  Created by Lucas Radouch
//  lucasradouch.com
//

import SwiftUI

struct TabsView: View {
    var body: some View {
        TabView {
            CommandsTab()
                .tabItem {
                    Label("Commands", systemImage: "terminal")
                }

            LogTab()
                .tabItem {
                    Label("Log", systemImage: "list.bullet.rectangle")
                }

            SettingsTab()
                .tabItem {
                    Label("Settings", systemImage: "gearshape")
                }

            InfoTab()
                .tabItem {
                    Label("Info", systemImage: "info.circle")
                }
        }
    }
}

struct TabsView_Previews: PreviewProvider {
    static var previews: some View {
        TabsView().environmentObject(CommandStore())
    }
}
